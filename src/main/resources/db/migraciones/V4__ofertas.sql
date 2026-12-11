-- SportX Chile - Migración V4: productos en oferta
-- Segura e idempotente: solo AGREGA una columna opcional. No borra ni modifica datos existentes
-- (salvo dejar en oferta dos productos de ejemplo, si aún no tienen precio de oferta).
--   mysql -u root -p sportx_db_v2 < V4__ofertas.sql

ALTER TABLE `productos`
  ADD COLUMN IF NOT EXISTS `precio_oferta` decimal(12,0) DEFAULT NULL
    COMMENT 'Precio rebajado; NULL = sin oferta' AFTER `precio`;

-- Ofertas de ejemplo para la vista Ofertas (se pueden cambiar desde el panel de administración).
UPDATE `productos` SET `precio_oferta` = 64990 WHERE `codigo` = 'RUN-001' AND `precio_oferta` IS NULL;
UPDATE `productos` SET `precio_oferta` = 19990 WHERE `codigo` = 'FUT-004' AND `precio_oferta` IS NULL;

-- Reversión:
--   ALTER TABLE `productos` DROP COLUMN `precio_oferta`;
