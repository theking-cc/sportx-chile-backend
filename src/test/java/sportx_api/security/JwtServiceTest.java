package sportx_api.security;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.time.Instant;
import java.time.temporal.ChronoUnit;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;

import com.nimbusds.jose.jwk.source.ImmutableSecret;

import sportx_api.model.Rol;
import sportx_api.model.Usuario;

/** Generación, verificación y renovación de tokens JWT (pauta IE3.3.1, punto 9b). */
class JwtServiceTest {

    private static final SecretKey CLAVE =
        new SecretKeySpec("clave-de-prueba-sportx-chile-256-bits!!".getBytes(), "HmacSHA256");

    private JwtService jwtService;
    private Usuario usuario;

    @BeforeEach
    void preparar() {
        jwtService = new JwtService(new NimbusJwtEncoder(new ImmutableSecret<>(CLAVE)), CLAVE, 60, 7);

        Rol rol = new Rol();
        rol.setNombre("CLIENTE");
        usuario = new Usuario();
        usuario.setId(42L);
        usuario.setEmail("cliente@gmail.com");
        usuario.setRol(rol);
    }

    @Test
    @DisplayName("El refresh token válido devuelve el id del usuario")
    void refreshValido() {
        assertEquals(42L, jwtService.validarRefreshToken(jwtService.generarRefreshToken(usuario)));
    }

    @Test
    @DisplayName("Un access token no sirve para renovar la sesión")
    void accessNoRenueva() {
        String access = jwtService.generarToken(usuario);
        assertThrows(JwtException.class, () -> jwtService.validarRefreshToken(access));
    }

    @Test
    @DisplayName("Un token alterado se rechaza")
    void tokenAlterado() {
        String refresh = jwtService.generarRefreshToken(usuario);
        String alterado = refresh.substring(0, refresh.length() - 4) + "AAAA";
        assertThrows(JwtException.class, () -> jwtService.validarRefreshToken(alterado));
    }

    @Test
    @DisplayName("Un refresh token vencido se rechaza")
    void refreshVencido() {
        Instant hace10Dias = Instant.now().minus(10, ChronoUnit.DAYS);
        JwtClaimsSet claims = JwtClaimsSet.builder()
            .issuer(JwtService.EMISOR)
            .issuedAt(hace10Dias)
            .expiresAt(hace10Dias.plus(7, ChronoUnit.DAYS))
            .subject("42")
            .claim(JwtService.CLAIM_TIPO, JwtService.TIPO_REFRESH)
            .build();
        String refresh = new NimbusJwtEncoder(new ImmutableSecret<>(CLAVE)).encode(
            JwtEncoderParameters.from(JwsHeader.with(MacAlgorithm.HS256).build(), claims)).getTokenValue();
        assertThrows(JwtException.class, () -> jwtService.validarRefreshToken(refresh));
    }

    @Test
    @DisplayName("Access y refresh token son distintos y el access dura 60 minutos")
    void tokensDistintos() {
        assertNotEquals(jwtService.generarToken(usuario), jwtService.generarRefreshToken(usuario));
        assertEquals(3600, jwtService.getExpirationSeconds());
    }
}
