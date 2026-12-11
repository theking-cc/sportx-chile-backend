-- SportX Chile - Migración V5: catálogo ampliado con imágenes
-- Segura e idempotente: agrega 7 productos nuevos (si su código no existe) y pone imagen
-- solo a los productos que aún no tienen una. No borra ni modifica otros datos.
-- Las imágenes se publican con el frontend en https://sportx-chile-frontend.onrender.com/productos/
--   mysql -u root -p sportx_db_v2 < V5__catalogo_con_imagenes.sql
INSERT IGNORE INTO `productos` (`codigo`,`nombre`,`descripcion`,`precio`,`precio_oferta`,`stock`,`stock_critico`,`imagen_url`,`id_categoria`,`activo`) VALUES
('BOX-007','Guantes de Boxeo 14 oz','Guantes de cuero sintético con acolchado multicapa, ideales para sparring y saco.',34990,29990,12,3,'https://sportx-chile-frontend.onrender.com/productos/guantes-boxeo-14oz.jpg',2,1),
('PES-008','Mancuernas Hexagonales 2 x 5 kg','Par de mancuernas de 5 kg con cabeza hexagonal de goma que no rueda.',39990,NULL,10,3,'https://sportx-chile-frontend.onrender.com/productos/mancuernas-hexagonales.jpg',2,1),
('SAL-009','Cuerda para Saltar Speed','Cuerda de acero recubierto con mangos de aluminio y rodamientos, largo ajustable.',9990,7990,25,5,'https://sportx-chile-frontend.onrender.com/productos/cuerda-saltar-speed.jpg',2,1),
('YOG-010','Mat de Yoga Antideslizante 6 mm','Mat de 183 x 61 cm y 6 mm de espesor, con correas para transportarlo.',19990,NULL,18,4,'https://sportx-chile-frontend.onrender.com/productos/mat-yoga.jpg',2,1),
('BOT-011','Botella Deportiva 750 ml','Botella reutilizable libre de BPA con tapa antiderrame y marcas de medida.',8990,NULL,40,8,'https://sportx-chile-frontend.onrender.com/productos/botella-deportiva.jpg',2,1),
('KET-012','Kettlebell 12 kg','Pesa rusa de hierro fundido con base plana y asa texturizada.',32990,27990,8,2,'https://sportx-chile-frontend.onrender.com/productos/kettlebell-12kg.jpg',2,1),
('RUN-013','Zapatillas Trail Grip','Zapatillas de trail con suela de tacos para tierra y barro, y puntera reforzada.',89990,NULL,9,3,'https://sportx-chile-frontend.onrender.com/productos/zapatillas-trail-grip.jpg',1,1);
UPDATE `productos` SET `imagen_url` = 'https://sportx-chile-frontend.onrender.com/productos/zapatillas-running-pro.jpg' WHERE `codigo` = 'RUN-001' AND (`imagen_url` IS NULL OR `imagen_url` = '');
UPDATE `productos` SET `imagen_url` = 'https://sportx-chile-frontend.onrender.com/productos/guia-rutina-fitness.jpg' WHERE `codigo` = 'FREE-003' AND (`imagen_url` IS NULL OR `imagen_url` = '');
UPDATE `productos` SET `imagen_url` = 'https://sportx-chile-frontend.onrender.com/productos/balon-futbol-profesional.jpg' WHERE `codigo` = 'FUT-004' AND (`imagen_url` IS NULL OR `imagen_url` = '');
UPDATE `productos` SET `imagen_url` = 'https://sportx-chile-frontend.onrender.com/productos/guantes-entrenamiento.jpg' WHERE `codigo` = 'SPORTX-006' AND (`imagen_url` IS NULL OR `imagen_url` = '');

-- Reversión:
--   DELETE FROM `productos` WHERE `codigo` IN ('BOX-007','PES-008','SAL-009','YOG-010','BOT-011','KET-012','RUN-013');
