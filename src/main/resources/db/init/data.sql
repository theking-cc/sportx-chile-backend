-- Datos base (idempotente: INSERT IGNORE no modifica filas existentes).
INSERT IGNORE INTO `roles` (`id_rol`,`nombre`,`descripcion`) VALUES
('1','Administrador','Administración completa'),
('2','Vendedor','Gestión de productos y pedidos'),
('3','Cliente','Compras y consulta de pedidos propios');

INSERT IGNORE INTO `regiones` (`id_region`,`nombre`) VALUES
('2','Región de Valparaíso'),
('1','Región Metropolitana de Santiago');

INSERT IGNORE INTO `comunas` (`id_comuna`,`id_region`,`nombre`) VALUES
('2','1','Providencia'),
('1','1','Santiago'),
('3','2','Viña del Mar');

INSERT IGNORE INTO `categorias` (`id_categoria`,`nombre`,`descripcion`,`activo`) VALUES
(1,'Calzado','Zapatillas y calzado deportivo',1),(2,'Equipamiento','Accesorios y equipos deportivos',1),(3,'Digital','Guías y rutinas digitales',1),(4,'Accesorios Deportivos','Accesorios para entrenamiento y deporte',0);

INSERT IGNORE INTO `productos` (`id_producto`,`codigo`,`nombre`,`descripcion`,`precio`,`precio_oferta`,`stock`,`stock_critico`,`imagen_url`,`id_categoria`,`activo`,`fecha_creacion`,`fecha_actualizacion`) VALUES
(1,'RUN-001','Zapatillas Running Pro','Zapatillas amortiguadas para entrenamiento',79990,64990,15,3,NULL,1,1,'2026-10-10 15:17:40','2026-10-10 15:17:40'),(2,'FIT-002','Banda de Resistencia Set','Set de 5 bandas elásticas de látex',12990,NULL,4,5,NULL,2,0,'2026-10-10 15:17:40','2026-10-12 20:12:25'),(3,'FREE-003','Guía Rutina Fitness PDF','Guía gratuita de entrenamiento funcional',0,NULL,999,10,NULL,3,1,'2026-10-10 15:17:40','2026-10-10 15:17:40'),(4,'FUT-004','Balón de Fútbol Profesional','Balón de fútbol tamaño 5',24990,19990,20,5,NULL,2,1,'2026-10-12 20:06:51','2026-10-12 20:06:51'),(5,'SPORTX-006','Guantes de Entrenamiento','Guantes deportivos para gimnasio',15990,NULL,30,5,NULL,2,1,'2026-10-12 20:31:26','2026-10-12 20:31:26'),(6,'TEST-SEG-001','Producto Prueba Seguridad','Prueba de permisos del cliente',10000,NULL,10,2,NULL,1,0,'2026-10-12 22:09:53','2026-10-12 22:12:11');

INSERT IGNORE INTO `usuarios` (`id_usuario`,`rut`,`nombre`,`apellidos`,`email`,`password_hash`,`id_rol`,`id_comuna`,`direccion`,`fecha_nacimiento`,`activo`) VALUES
('2','22222222-2','Administrador','SportX','admin@sportx.test','$2a$10$3C0g1IWmjJyw3gHUMUWakudhIPfK/1wW5PGQXvNSPrwhvvtIECaDy','1','1','Dirección de prueba SportX',NULL,'1'),
('1','11111111-1','Cliente','Prueba SportX','cliente.prueba@example.com','$2a$10$3C0g1IWmjJyw3gHUMUWakudhIPfK/1wW5PGQXvNSPrwhvvtIECaDy','3','2','Nueva 456','2000-05-15','1'),
('3','33333333-3','Vendedor','SportX','vendedor@sportx.test','$2a$10$3C0g1IWmjJyw3gHUMUWakudhIPfK/1wW5PGQXvNSPrwhvvtIECaDy','2','1','Dirección de prueba SportX',NULL,'1');

-- V5: catálogo ampliado con fotografía para cada producto (Unsplash, licencia libre). Idempotente: no duplica productos
-- ni pisa imágenes cargadas desde el panel (solo reemplaza las vacías o las ilustraciones anteriores).
INSERT IGNORE INTO `productos` (`codigo`,`nombre`,`descripcion`,`precio`,`precio_oferta`,`stock`,`stock_critico`,`imagen_url`,`id_categoria`,`activo`) VALUES
('BOX-007','Guantes de Boxeo 14 oz','Guantes de cuero sintético con acolchado multicapa, ideales para sparring y saco.',34990,29990,12,3,'https://images.unsplash.com/photo-1780840156934-3ccb8dc05aa8?auto=format&fit=crop&w=900&q=80',2,1),
('PES-008','Mancuernas Hexagonales 2 x 5 kg','Par de mancuernas de 5 kg con cabeza hexagonal de goma que no rueda.',39990,NULL,10,3,'https://images.unsplash.com/photo-1638536532686-d610adfc8e5c?auto=format&fit=crop&w=900&q=80',2,1),
('SAL-009','Cuerda para Saltar Speed','Cuerda de acero recubierto con mangos de aluminio y rodamientos, largo ajustable.',9990,7990,25,5,'https://images.unsplash.com/photo-1516876345887-6dd74f80787a?auto=format&fit=crop&w=900&q=80',2,1),
('YOG-010','Mat de Yoga Antideslizante 6 mm','Mat de 183 x 61 cm y 6 mm de espesor, con correas para transportarlo.',19990,NULL,18,4,'https://images.unsplash.com/photo-1763004871583-4183d64096b1?auto=format&fit=crop&w=900&q=80',2,1),
('BOT-011','Botella Deportiva 750 ml','Botella reutilizable libre de BPA con tapa antiderrame y marcas de medida.',8990,NULL,40,8,'https://images.unsplash.com/photo-1664714628878-9d2aa898b9e3?auto=format&fit=crop&w=900&q=80',2,1),
('KET-012','Kettlebell 12 kg','Pesa rusa de hierro fundido con base plana y asa texturizada.',32990,27990,8,2,'https://images.unsplash.com/photo-1754839004013-0276d56bc0e7?auto=format&fit=crop&w=900&q=80',2,1),
('RUN-013','Zapatillas Trail Grip','Zapatillas de trail con suela de tacos para tierra y barro, y puntera reforzada.',89990,NULL,9,3,'https://images.unsplash.com/photo-1580058572462-98e2c0e0e2f0?auto=format&fit=crop&w=900&q=80',1,1);
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1560769629-975ec94e6a86?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'RUN-001' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'FREE-003' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1575361204480-aadea25e6e68?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'FUT-004' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1557127972-1c446ea89ea5?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'SPORTX-006' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1780840156934-3ccb8dc05aa8?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'BOX-007' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1638536532686-d610adfc8e5c?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'PES-008' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1516876345887-6dd74f80787a?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'SAL-009' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1763004871583-4183d64096b1?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'YOG-010' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1664714628878-9d2aa898b9e3?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'BOT-011' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1754839004013-0276d56bc0e7?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'KET-012' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');
UPDATE `productos` SET `imagen_url` = 'https://images.unsplash.com/photo-1580058572462-98e2c0e0e2f0?auto=format&fit=crop&w=900&q=80' WHERE `codigo` = 'RUN-013' AND (`imagen_url` IS NULL OR `imagen_url` = '' OR `imagen_url` LIKE '%onrender.com/productos/%');

