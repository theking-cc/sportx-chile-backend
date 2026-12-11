-- SportX Chile - Migración V5: catálogo ampliado con imágenes
-- Segura e idempotente: agrega 7 productos nuevos (si su código no existe) y pone imagen
-- solo a los productos que aún no tienen una. No borra ni modifica otros datos.
-- Fotografías de Unsplash (https://unsplash.com/license: uso comercial libre, sin atribución obligatoria).
--   mysql -u root -p sportx_db_v2 < V5__catalogo_con_imagenes.sql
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

-- Reversión:
--   DELETE FROM `productos` WHERE `codigo` IN ('BOX-007','PES-008','SAL-009','YOG-010','BOT-011','KET-012','RUN-013');
