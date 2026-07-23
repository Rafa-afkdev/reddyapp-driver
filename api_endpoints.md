# Documentación de Endpoints API - Ecosistema Reddy

Esta guía exhaustiva detalla todos los endpoints de la API del ecosistema **Reddy** (`https://reddyapp.tech/backend/`) utilizados por la app de comercios (**Reddy Store**), la app de usuarios (**Reddy Clientes**) y el panel web de administración (**CRM Dashboard**).

---

## 1. App de Comercios (Reddy Store)

Endpoints específicos utilizados por los comercios para su autenticación, control de catálogo, promociones, reportes y órdenes.

### A) Autenticación y Acceso (`store_auth_api.php`)
*   **Inicio de Sesión (`POST`)**:
    *   *Body*: `{"action": "login", "email": "...", "password": "..."}`
    *   *Detalle*: Si la clave ingresada es temporal (`is_temp_password = 1`), retorna `{"success": false, "require_password_change": true}` para disparar el flujo de reinicio.
*   **Registro (`POST`)**:
    *   *Body*: `{"action": "register", "business_name": "...", "email": "...", "phone": "...", "password": "..."}`
*   **Recuperar Contraseña (`POST`)**:
    *   *Body*: `{"action": "recover_password", "email": "..."}`
    *   *Detalle*: Genera una contraseña temporal numérica de 6 dígitos, la establece en el registro y envía el correo.
*   **Cambiar Contraseña Temporal (`POST`)**:
    *   *Body*: `{"action": "change_password", "email": "...", "password": "..."}`
    *   *Detalle*: Cambia la contraseña temporal por una nueva definitiva.
*   **Establecer Contraseña Administrativa (`POST`)**:
    *   *Body*: `{"action": "set_password", "store_id": 1, "password": "..."}`

### B) Gestión del Comercio (`store_api.php`)
*   **Dashboard y Datos (`GET`)**: `store_api.php?store_id={id}`
*   **Cambiar Estado de Operación (`POST`)**: `store_api.php?action=toggle_open&store_id={id}`
    *   *Body*: `{"is_open": 1}` o `0`
*   **Actualizar Datos del Perfil (`PUT`)**: `store_api.php?store_id={id}`
    *   *Body*: `{ "business_name": "...", "phone": "...", ... }`

### C) Productos del Comercio (`products_api.php`)
*   **Listar Productos (`GET`)**: `products_api.php?store_id={id}&search={query}`
*   **Detalle de Producto (`GET`)**: `products_api.php?store_id={id}&id={product_id}`
*   **Crear Producto (`POST`)**: `products_api.php?store_id={id}`
*   **Actualizar Producto (`PUT`)**: `products_api.php?id={product_id}&store_id={id}`
*   **Habilitar / Deshabilitar (`POST`)**: `products_api.php?action=toggle&store_id={id}`
    *   *Body*: `{"id": 123, "is_active": 1}` (o `0`)
*   **Marcar sin Stock (`POST`)**: `products_api.php?action=out_of_stock&store_id={id}`
    *   *Body*: `{"id": 123, "is_out_of_stock": 1}` (o `0`)
*   **Eliminar Producto (`DELETE`)**: `products_api.php?id={product_id}&store_id={id}`

### D) Carga de Archivos (`upload_image.php`)
*   **Subir Foto (`POST` Multipart)**: `upload_image.php` con archivo `image`

### E) Promociones y Cupones (`promotions_api.php`)
*   **Listar Promociones (`GET`)**: `promotions_api.php?store_id={id}&status={status}`
*   **Crear Promoción (`POST`)**: `promotions_api.php?store_id={id}`
*   **Modificar Promoción (`PUT`)**: `promotions_api.php?id={promo_id}&store_id={id}`
*   **Publicar Promoción (`POST`)**: `promotions_api.php?action=publish&store_id={id}`
    *   *Body*: `{"id": {promo_id}}`
*   **Pausar Promoción (`POST`)**: `promotions_api.php?action=pause&store_id={id}`
    *   *Body*: `{"id": {promo_id}}`
*   **Eliminar Promoción (`DELETE`)**: `promotions_api.php?id={promo_id}&store_id={id}`

### F) Órdenes y Ventas (`orders_api.php`)
*   **Listar Órdenes (`GET`)**: `orders_api.php?store_id={id}&status={status}&date={date}`
*   **Detalle de Órden (`GET`)**: `orders_api.php?store_id={id}&id={order_id}`
*   **Actualizar Estado de Órden (`PUT`)**: `orders_api.php?id={order_id}&store_id={id}`
    *   *Body*: `{"status": "preparando"}` (Estados: `pendiente`, `aceptada`, `preparando`, `lista`, `entregada`, `cancelada`)
*   **Resumen de Ventas y Reportes (`GET`)**: `orders_api.php?store_id={id}&action=sales_summary`

### G) Abastecimiento B2B (`supplier_offers_api.php`)
*   **Listar Ofertas de Suplidores (`GET`)**: `supplier_offers_api.php?category={category}`
*   **Detalle de Oferta (`GET`)**: `supplier_offers_api.php?id={offer_id}`
*   **Ordenar Pedido a Suplidor (`POST`)**: `supplier_offers_api.php?action=order`
    *   *Body*: `{"store_id": 1, "offer_id": 2, "quantity": 10}`
*   **Guardar Oferta Favorita (`POST`)**: `supplier_offers_api.php?action=save`
    *   *Body*: `{"store_id": 1, "offer_id": 2}`

---

## 2. App de Clientes (Reddy Clientes)

Endpoints utilizados por los clientes finales para registrarse, buscar locales, ver publicaciones en el feed y comprar.

### A) Autenticación de Clientes (`client_auth_api.php`)
*   **Iniciar Sesión (`POST`)**:
    *   *Body*: `{"action": "login", "email": "...", "password": "..."}`
*   **Registrar Cuenta (`POST`)**:
    *   *Body*: `{"action": "register", "name": "...", "email": "...", "password": "..."}`

### B) Catálogo de Comercios (`client_stores_api.php`)
*   **Listar Comercios Activos (`GET`)**: `client_stores_api.php?search={query}&category={category}`
*   **Detalle de Comercio (`GET`)**: `client_stores_api.php?id={store_id}`
    *   *Detalle*: Retorna información de la tienda, productos organizados por categoría, promociones y horarios.

### C) Catálogo Global de Productos (`client_products_api.php`)
*   **Listar Productos (`GET`)**: `client_products_api.php?search={query}&category={category}&limit={limit}`
*   **Categorías Disponibles (`GET`)**: `client_products_api.php?action=categories`
    *   *Detalle*: Retorna la lista única de categorías de productos que tienen al menos un producto visible.

### D) Feed de Publicaciones y Promociones (`client_feed_api.php`)
*   **Obtener Publicaciones (`GET`)**: `client_feed_api.php?user_id={id}&limit={limit}`
    *   *Detalle*: Retorna publicaciones activas con información de likes, comentarios y estado del comercio correspondiente.

---

## 3. Panel de Administración y CRM (Dashboard)

Endpoints utilizados por los agentes de soporte y administradores para resolver incidencias, gestionar configuraciones, base de conocimientos e integraciones.

### A) Autenticación General (`login.php` y `register_user.php`)
*   **Login Dashboard (`POST`)**: `login.php`
    *   *Body*: `{"email": "...", "password": "..."}`
*   **Registro Admin/Agente (`POST`)**: `register_user.php`
    *   *Body*: `{"email": "...", "password": "...", "name": "...", "role": "admin/agent"}`

### B) Gestión de Incidencias / Soporte (`add_incident.php`, `get_incidents.php`, `update_incident.php`)
*   **Listar Incidencias (`GET`)**: `get_incidents.php`
*   **Crear Incidencia (`POST`)**: `add_incident.php`
    *   *Body*: `{ "reporter_id": 12, "client": "...", "category": "...", "description": "...", "priority": "..." }`
*   **Actualizar Incidencia / Notas (`POST`)**: `update_incident.php`
    *   *Body*: `{ "id": "INC-2041", "status": "Resuelto", "comments": "...", "assigned_agent_id": 1 }`
*   **Subir Evidencia de Soporte (`POST` Multipart)**: `upload_evidence.php` con archivo `evidence`

### C) Base de Conocimientos KB (`get_kb.php`, `save_kb.php`, `delete_kb.php`)
*   **Obtener Artículos (`GET`)**: `get_kb.php`
*   **Guardar / Editar Artículo (`POST`)**: `save_kb.php`
    *   *Body*: `{ "id": 1, "title": "...", "content": "...", "category": "...", "audience": "..." }`
*   **Eliminar Artículo (`POST`)**: `delete_kb.php`
    *   *Body*: `{"id": 1}`

### D) Plantillas de Respuesta KB (`get_templates.php`, `save_template.php`, `delete_template.php`)
*   **Obtener Plantillas (`GET`)**: `get_templates.php`
*   **Guardar / Editar Plantilla (`POST`)**: `save_template.php`
    *   *Body*: `{ "id": 1, "title": "...", "template_text": "...", "category": "..." }`
*   **Eliminar Plantilla (`POST`)**: `delete_template.php`
    *   *Body*: `{"id": 1}`

### E) Ajustes Globales de Sistema (`get_settings.php`, `save_settings.php`)
*   **Obtener Ajustes (`GET`)**: `get_settings.php`
    *   *Detalle*: Retorna configuraciones de Stripe, Paypal, comisiones, tarifas de entrega y Google Maps.
*   **Guardar Ajustes (`POST`)**: `save_settings.php`
    *   *Body*: `{ "stripe_public_key": "...", "commission_rate": "15.0", ... }`

### F) Usuarios del Dashboard (`get_dashboard_users.php`, `save_dashboard_user.php`, `delete_dashboard_user.php`)
*   **Listar Usuarios (`GET`)**: `get_dashboard_users.php`
*   **Registrar / Modificar Permisos (`POST`)**: `save_dashboard_user.php`
    *   *Body*: `{ "id": 1, "name": "...", "role": "agent", "permissions": ["incidents_view", "settings_edit"] }`
*   **Eliminar Usuario (`POST`)**: `delete_dashboard_user.php`
    *   *Body*: `{"id": 1}`

### G) Logs y Auditoría (`get_audit_logs.php`)
*   **Obtener Historial de Acciones (`GET`)**: `get_audit_logs.php`

### H) Utilidades y Tareas Cron (`cleanup_demo.php`, `cron_clean_feed.php`, `migration.php`)
*   **Limpieza de Demo (`GET`)**: `cleanup_demo.php?confirm=SI` (Borra los datos de prueba y deja la BD en blanco para producción).
*   **Limpieza Cron del Feed (`GET`)**: `cron_clean_feed.php?token={token}` (Remueve banners promocionales expirados).
*   **Migración de Base de Datos (`GET`)**: `migration.php` (Aplica comandos ALTER de estructura en la BD).
