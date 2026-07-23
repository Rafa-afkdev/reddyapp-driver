<?php
/**
 * logistics_integrations_api.php
 * 
 * Endpoints expuestos por Reddy App para recibir datos (eventos y GPS)
 * desde los sistemas de logística externos (Marca Blanca).
 * 
 * Basado en Pliego Técnico v2.0 - Sección 17
 */

header('Content-Type: application/json; charset=utf-8');

// Configuración básica de base de datos
require_once 'db_config.php';

// Obtener la acción solicitada (por simplicidad, usaremos un parámetro GET 'action')
// Rutas equivalentes en REST: /api/v1/integrations/logistics/{action}
$action = isset($_GET['action']) ? $_GET['action'] : '';

// Leer el body (payload JSON)
$raw_body = file_get_contents('php://input');
$payload = json_decode($raw_body, true);

// Función básica para verificar token JWT en los headers (Mock / Estructura base)
function verifyJWT() {
    $headers = apache_request_headers();
    if (!isset($headers['Authorization'])) {
        http_response_code(401);
        echo json_encode(['error' => 'Missing Authorization header']);
        exit;
    }
    // Lógica real de JWT iría aquí (ej. Firebase JWT o similar)
    // Para propósitos de esta implementación inicial, asumimos validación exitosa.
    return true;
}

switch ($action) {
    case 'health':
        // GET /api/v1/integrations/logistics/health
        // Prueba de conectividad
        if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
            http_response_code(405);
            echo json_encode(['error' => 'Method Not Allowed']);
            exit;
        }
        
        echo json_encode([
            'status' => 'healthy',
            'timestamp' => date('Y-m-d\TH:i:s\Z'),
            'version' => '2.0'
        ]);
        break;

    case 'delivery-events':
        // POST /api/v1/integrations/logistics/delivery-events
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            http_response_code(405);
            echo json_encode(['error' => 'Method Not Allowed']);
            exit;
        }

        verifyJWT();

        // Validar campos mínimos requeridos
        if (!isset($payload['event_id'], $payload['tenant_id'], $payload['delivery_id'], $payload['order_id'], $payload['event_type'], $payload['status'], $payload['sequence'])) {
            http_response_code(400);
            echo json_encode(['error' => 'Missing required fields']);
            exit;
        }

        try {
            $stmt = $pdo->prepare("INSERT INTO delivery_events 
                (event_id, tenant_id, delivery_id, order_id, event_type, status, previous_status, sequence, actor_type, actor_user_id, lat, lng, accuracy_m, occurred_at) 
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)");
            
            $stmt->execute([
                $payload['event_id'],
                $payload['tenant_id'],
                $payload['delivery_id'],
                $payload['order_id'],
                $payload['event_type'],
                $payload['status'],
                $payload['previous_status'] ?? null,
                $payload['sequence'],
                $payload['actor']['type'] ?? null,
                $payload['actor']['user_id'] ?? null,
                $payload['location']['lat'] ?? null,
                $payload['location']['lng'] ?? null,
                $payload['location']['accuracy_m'] ?? null,
                date('Y-m-d H:i:s') // Usar el timestamp actual o el del payload si se provee
            ]);

            http_response_code(201);
            echo json_encode(['success' => true, 'message' => 'Event recorded successfully']);
            
        } catch (PDOException $e) {
            http_response_code(500);
            echo json_encode(['error' => 'Database error', 'details' => $e->getMessage()]);
        }
        break;

    case 'locations':
        // POST /api/v1/integrations/logistics/locations
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            http_response_code(405);
            echo json_encode(['error' => 'Method Not Allowed']);
            exit;
        }

        verifyJWT();

        // Extraer atributos
        if (!isset($payload['event_id'], $payload['event_type'], $payload['point'])) {
            http_response_code(400);
            echo json_encode(['error' => 'Missing required location fields']);
            exit;
        }

        $point = $payload['point'];
        
        // En una implementación real, tenant_id y delivery_id vendrían del payload o JWT
        $tenant_id = $payload['tenant_id'] ?? 'unknown_tenant';
        $delivery_id = $payload['delivery_id'] ?? 'unknown_delivery';

        try {
            $stmt = $pdo->prepare("INSERT INTO delivery_locations 
                (point_id, tenant_id, delivery_id, lat, lng, accuracy_m, sequence, captured_at) 
                VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
            
            $stmt->execute([
                $payload['event_id'], // Usamos event_id como point_id único
                $tenant_id,
                $delivery_id,
                $point['lat'],
                $point['lng'],
                $point['accuracy_m'] ?? null,
                $point['sequence'] ?? null,
                $point['captured_at'] ?? date('Y-m-d H:i:s')
            ]);

            http_response_code(201);
            echo json_encode(['success' => true, 'message' => 'Location recorded successfully']);
            
        } catch (PDOException $e) {
            http_response_code(500);
            echo json_encode(['error' => 'Database error', 'details' => $e->getMessage()]);
        }
        break;

    default:
        http_response_code(404);
        echo json_encode(['error' => 'Endpoint not found']);
        break;
}
?>
