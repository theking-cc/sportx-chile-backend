-- Esquema de sportx_db_v2 para la base en la nube (idempotente: solo crea lo que falta).
CREATE TABLE IF NOT EXISTS `regiones` (
  `id_region` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) NOT NULL,
  PRIMARY KEY (`id_region`),
  UNIQUE KEY `uq_regiones_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `comunas` (
  `id_comuna` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_region` int(10) unsigned NOT NULL,
  `nombre` varchar(100) NOT NULL,
  PRIMARY KEY (`id_comuna`),
  UNIQUE KEY `uq_comuna_region` (`id_region`,`nombre`),
  CONSTRAINT `fk_comunas_region` FOREIGN KEY (`id_region`) REFERENCES `regiones` (`id_region`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `roles` (
  `id_rol` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `nombre` varchar(50) NOT NULL,
  `descripcion` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id_rol`),
  UNIQUE KEY `uq_roles_nombre` (`nombre`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `usuarios` (
  `id_usuario` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `rut` varchar(12) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `apellidos` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `google_sub` varchar(255) DEFAULT NULL COMMENT 'Identificador estable de la cuenta Google (claim sub)',
  `id_rol` int(10) unsigned NOT NULL,
  `id_comuna` int(10) unsigned NOT NULL,
  `direccion` varchar(300) NOT NULL,
  `fecha_nacimiento` date DEFAULT NULL,
  `activo` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `fecha_creacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_usuario`),
  UNIQUE KEY `uq_usuarios_rut` (`rut`),
  UNIQUE KEY `uq_usuarios_email` (`email`),
  UNIQUE KEY `uq_usuarios_google_sub` (`google_sub`),
  KEY `fk_usuarios_rol` (`id_rol`),
  KEY `fk_usuarios_comuna` (`id_comuna`),
  CONSTRAINT `fk_usuarios_comuna` FOREIGN KEY (`id_comuna`) REFERENCES `comunas` (`id_comuna`),
  CONSTRAINT `fk_usuarios_rol` FOREIGN KEY (`id_rol`) REFERENCES `roles` (`id_rol`),
  CONSTRAINT `ck_usuarios_activo` CHECK (`activo` in (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `carritos` (
  `id_carrito` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_usuario` int(10) unsigned NOT NULL,
  `codigo_cupon` varchar(50) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_carrito`),
  UNIQUE KEY `uq_carritos_usuario` (`id_usuario`),
  CONSTRAINT `fk_carritos_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `categorias` (
  `id_categoria` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `activo` tinyint(3) unsigned NOT NULL DEFAULT 1,
  PRIMARY KEY (`id_categoria`),
  UNIQUE KEY `uq_categorias_nombre` (`nombre`),
  CONSTRAINT `ck_categorias_activo` CHECK (`activo` in (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `productos` (
  `id_producto` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `codigo` varchar(50) NOT NULL,
  `nombre` varchar(100) NOT NULL,
  `descripcion` text DEFAULT NULL,
  `precio` decimal(12,0) NOT NULL DEFAULT 0,
  `precio_oferta` decimal(12,0) DEFAULT NULL COMMENT 'Precio rebajado; NULL = sin oferta',
  `stock` int(11) NOT NULL DEFAULT 0,
  `stock_critico` int(11) NOT NULL DEFAULT 5,
  `imagen_url` varchar(500) DEFAULT NULL,
  `id_categoria` int(10) unsigned NOT NULL,
  `activo` tinyint(3) unsigned NOT NULL DEFAULT 1,
  `fecha_creacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_producto`),
  UNIQUE KEY `uq_productos_codigo` (`codigo`),
  KEY `fk_productos_categoria` (`id_categoria`),
  CONSTRAINT `fk_productos_categoria` FOREIGN KEY (`id_categoria`) REFERENCES `categorias` (`id_categoria`),
  CONSTRAINT `ck_productos_precio` CHECK (`precio` >= 0),
  CONSTRAINT `ck_productos_stock` CHECK (`stock` >= 0),
  CONSTRAINT `ck_productos_stock_critico` CHECK (`stock_critico` >= 0),
  CONSTRAINT `ck_productos_activo` CHECK (`activo` in (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `detalle_carrito` (
  `id_detalle_carrito` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_carrito` int(10) unsigned NOT NULL,
  `id_producto` int(10) unsigned NOT NULL,
  `cantidad` int(11) NOT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_detalle_carrito`),
  UNIQUE KEY `uq_carrito_producto` (`id_carrito`,`id_producto`),
  KEY `fk_detalle_carrito_producto` (`id_producto`),
  CONSTRAINT `fk_detalle_carrito_carrito` FOREIGN KEY (`id_carrito`) REFERENCES `carritos` (`id_carrito`) ON DELETE CASCADE,
  CONSTRAINT `fk_detalle_carrito_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`),
  CONSTRAINT `ck_carrito_cantidad` CHECK (`cantidad` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `ordenes` (
  `id_orden` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_usuario` int(10) unsigned NOT NULL,
  `fecha_orden` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `estado` enum('Pendiente','Preparando','Enviado','Entregado','Cancelado') NOT NULL DEFAULT 'Pendiente',
  `subtotal` decimal(12,0) NOT NULL,
  `descuento` decimal(12,0) NOT NULL DEFAULT 0,
  `monto_total` decimal(12,0) NOT NULL,
  `codigo_cupon` varchar(50) DEFAULT NULL,
  `destinatario` varchar(150) NOT NULL,
  `email_contacto` varchar(100) NOT NULL,
  `direccion_entrega` varchar(300) NOT NULL,
  `region_entrega` varchar(100) NOT NULL,
  `comuna_entrega` varchar(100) NOT NULL,
  `fecha_cancelacion` datetime DEFAULT NULL,
  `stock_repuesto` tinyint(3) unsigned NOT NULL DEFAULT 0,
  `fecha_actualizacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_orden`),
  KEY `idx_ordenes_usuario_fecha` (`id_usuario`,`fecha_orden`),
  KEY `idx_ordenes_estado_fecha` (`estado`,`fecha_orden`),
  CONSTRAINT `fk_ordenes_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`),
  CONSTRAINT `ck_ordenes_subtotal` CHECK (`subtotal` >= 0),
  CONSTRAINT `ck_ordenes_descuento` CHECK (`descuento` >= 0 and `descuento` <= `subtotal`),
  CONSTRAINT `ck_ordenes_total` CHECK (`monto_total` = `subtotal` - `descuento`),
  CONSTRAINT `ck_ordenes_stock_repuesto` CHECK (`stock_repuesto` in (0,1)),
  CONSTRAINT `ck_ordenes_reposicion` CHECK (`stock_repuesto` = 0 or `estado` = 'Cancelado')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `detalle_orden` (
  `id_detalle` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_orden` int(10) unsigned NOT NULL,
  `id_producto` int(10) unsigned NOT NULL,
  `codigo_producto` varchar(50) NOT NULL,
  `nombre_producto` varchar(100) NOT NULL,
  `cantidad` int(11) NOT NULL,
  `precio_unitario` decimal(12,0) NOT NULL,
  `subtotal` decimal(12,0) NOT NULL,
  PRIMARY KEY (`id_detalle`),
  UNIQUE KEY `uq_orden_producto` (`id_orden`,`id_producto`),
  KEY `fk_detalle_orden_producto` (`id_producto`),
  CONSTRAINT `fk_detalle_orden_orden` FOREIGN KEY (`id_orden`) REFERENCES `ordenes` (`id_orden`),
  CONSTRAINT `fk_detalle_orden_producto` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id_producto`),
  CONSTRAINT `ck_detalle_orden_cantidad` CHECK (`cantidad` > 0),
  CONSTRAINT `ck_detalle_orden_precio` CHECK (`precio_unitario` >= 0),
  CONSTRAINT `ck_detalle_orden_subtotal` CHECK (`subtotal` = `cantidad` * `precio_unitario`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `mensajes_contacto` (
  `id_mensaje` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_usuario` int(10) unsigned DEFAULT NULL,
  `nombre` varchar(150) NOT NULL,
  `email` varchar(100) NOT NULL,
  `asunto` varchar(150) NOT NULL,
  `mensaje` text NOT NULL,
  `estado` enum('Nuevo','Leido','Respondido') NOT NULL DEFAULT 'Nuevo',
  `fecha_creacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_mensaje`),
  KEY `idx_mensajes_estado_fecha` (`estado`,`fecha_creacion`),
  KEY `fk_mensajes_usuario` (`id_usuario`),
  CONSTRAINT `fk_mensajes_usuario` FOREIGN KEY (`id_usuario`) REFERENCES `usuarios` (`id_usuario`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `pagos` (
  `id_pago` int(10) unsigned NOT NULL AUTO_INCREMENT,
  `id_orden` int(10) unsigned NOT NULL,
  `proveedor` varchar(30) NOT NULL DEFAULT 'WEBPAY_PLUS',
  `orden_compra` varchar(26) NOT NULL COMMENT 'buy_order enviado a Transbank',
  `token` varchar(100) DEFAULT NULL,
  `monto` decimal(12,0) NOT NULL,
  `estado` enum('INICIADO','APROBADO','RECHAZADO','ANULADO','ERROR') NOT NULL DEFAULT 'INICIADO',
  `codigo_respuesta` int(11) DEFAULT NULL,
  `codigo_autorizacion` varchar(20) DEFAULT NULL,
  `tipo_pago` varchar(5) DEFAULT NULL COMMENT 'VD débito, VN crédito, VC cuotas, VP prepago...',
  `cuotas` int(11) DEFAULT NULL,
  `ultimos_digitos` varchar(4) DEFAULT NULL,
  `fecha_creacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `fecha_actualizacion` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id_pago`),
  UNIQUE KEY `uq_pagos_orden_compra` (`orden_compra`),
  UNIQUE KEY `uq_pagos_token` (`token`),
  KEY `idx_pagos_orden` (`id_orden`),
  CONSTRAINT `fk_pagos_orden` FOREIGN KEY (`id_orden`) REFERENCES `ordenes` (`id_orden`),
  CONSTRAINT `ck_pagos_monto` CHECK (`monto` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- V4: precio de oferta en bases creadas antes de esta columna (idempotente).
ALTER TABLE `productos`
  ADD COLUMN IF NOT EXISTS `precio_oferta` decimal(12,0) DEFAULT NULL
    COMMENT 'Precio rebajado; NULL = sin oferta' AFTER `precio`;
