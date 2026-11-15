package sportx_api.config;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.Base64;

import org.junit.jupiter.api.Test;

class JwtConfigTest {

    @Test
    void aceptaBase64DeTreintaYDosBytes() {
        byte[] original = new byte[32];
        original[0] = 7;
        assertThat(JwtConfig.claveDe(Base64.getEncoder().encodeToString(original))).isEqualTo(original);
    }

    @Test
    void derivaClaveDeTextoLargo() {
        assertThat(JwtConfig.claveDe("aB3dE5fG7hJ9kL2mN4pQ6rS8tU0vW1xY")).hasSize(32);
    }

    @Test
    void rechazaClaveCorta() {
        assertThatThrownBy(() -> JwtConfig.claveDe("corta")).hasMessageContaining("256 bits");
    }
}
