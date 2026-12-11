package sportx_api.model;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.math.BigDecimal;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

/** Regla de negocio de la vista Ofertas: precio que paga el cliente. */
class ProductoOfertaTest {

    private Producto producto(String precio, String oferta) {
        Producto p = new Producto();
        p.setPrecio(new BigDecimal(precio));
        p.setPrecioOferta(oferta == null ? null : new BigDecimal(oferta));
        return p;
    }

    @Test
    @DisplayName("Sin precio de oferta se cobra el precio normal")
    void sinOferta() {
        Producto p = producto("24990", null);
        assertFalse(p.isEnOferta());
        assertEquals(new BigDecimal("24990"), p.getPrecioVenta());
    }

    @Test
    @DisplayName("Con oferta menor se cobra el precio de oferta")
    void conOferta() {
        Producto p = producto("24990", "19990");
        assertTrue(p.isEnOferta());
        assertEquals(new BigDecimal("19990"), p.getPrecioVenta());
    }

    @Test
    @DisplayName("Una oferta igual o mayor al precio no cuenta como oferta")
    void ofertaInvalida() {
        Producto p = producto("24990", "24990");
        assertFalse(p.isEnOferta());
        assertEquals(new BigDecimal("24990"), p.getPrecioVenta());
    }
}
