<?php
/**
 * logistics_webhook_client.php
 * 
 * Utilidad de Reddy App para disparar eventos hacia la plataforma
 * de Logística Marca Blanca.
 * 
 * Implementa la firma de seguridad HMAC-SHA256 y requerimientos
 * del Pliego Técnico v2.0 - Sección 17.
 */

class LogisticsWebhookClient {
    
    /**
     * Envía un webhook firmado al endpoint de logística.
     * 
     * @param string $webhook_url URL del tenant logístico
     * @param string $secret_key Llave secreta para la firma HMAC
     * @param string $event_type Tipo de evento (ej. 'order.logistics.requested')
     * @param array $payload Datos del evento a enviar
     * @param string $idempotency_key Clave única para evitar duplicados
     * @param string $correlation_id ID de la orden en Reddy App
     * @return array Respuesta y código HTTP
     */
    public static function sendWebhook($webhook_url, $secret_key, $event_type, $payload, $idempotency_key, $correlation_id) {
        $timestamp = date('Y-m-d\TH:i:s\Z');
        $event_id = 'evt_' . uniqid('', true);
        
        // Agregar metadata obligatoria al payload
        $payload['event_id'] = $event_id;
        $payload['event_type'] = $event_type;
        $payload['schema_version'] = "1.0";
        $payload['occurred_at'] = $timestamp;
        $payload['correlation_id'] = $correlation_id;

        $json_payload = json_encode($payload);

        // Crear la firma HMAC-SHA256 (timestamp + '.' + raw_body)
        $data_to_sign = $timestamp . '.' . $json_payload;
        $signature = hash_hmac('sha256', $data_to_sign, $secret_key);

        // Preparar los headers requeridos
        $headers = [
            'Content-Type: application/json; charset=utf-8',
            'X-Event-Id: ' . $event_id,
            'X-Event-Type: ' . $event_type,
            'X-Timestamp: ' . $timestamp,
            'X-Signature: ' . $signature,
            'Idempotency-Key: ' . $idempotency_key,
            'X-Correlation-Id: ' . $correlation_id
        ];

        // Inicializar cURL
        $ch = curl_init($webhook_url);
        curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
        curl_setopt($ch, CURLOPT_POST, true);
        curl_setopt($ch, CURLOPT_POSTFIELDS, $json_payload);
        curl_setopt($ch, CURLOPT_HTTPHEADER, $headers);
        curl_setopt($ch, CURLOPT_TIMEOUT, 5); // Timeout de 5s para no bloquear a Reddy

        $response = curl_exec($ch);
        $http_code = curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $error = curl_error($ch);
        
        curl_close($ch);

        return [
            'success' => ($http_code >= 200 && $http_code < 300),
            'http_code' => $http_code,
            'response' => $response,
            'error' => $error
        ];
    }

    /**
     * Helper para disparar cuando se confirma una orden.
     */
    public static function notifyOrderConfirmed($webhook_url, $secret_key, $order_data) {
        $correlation_id = 'cor_' . $order_data['order_id'];
        $idempotency_key = 'idem_confirm_' . $order_data['order_id'];
        
        // Asumiendo que order_data ya viene con el formato requerido:
        // tenant, merchant, order, customer, destination
        return self::sendWebhook(
            $webhook_url, 
            $secret_key, 
            'order.logistics.requested', 
            $order_data, 
            $idempotency_key, 
            $correlation_id
        );
    }

    /**
     * Helper para disparar cuando se cancela una orden.
     */
    public static function notifyOrderCancelled($webhook_url, $secret_key, $order_id, $reason) {
        $correlation_id = 'cor_' . $order_id;
        $idempotency_key = 'idem_cancel_' . $order_id;
        
        $payload = [
            'order_id' => $order_id,
            'reason' => $reason
        ];

        return self::sendWebhook(
            $webhook_url, 
            $secret_key, 
            'order.delivery.cancelled', 
            $payload, 
            $idempotency_key, 
            $correlation_id
        );
    }
}
?>
