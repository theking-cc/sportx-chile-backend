
package sportx_api.config;

import java.util.Base64;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;

import com.nimbusds.jose.jwk.source.ImmutableSecret;

import sportx_api.security.UsuarioJwtValidator;

@Configuration
public class JwtConfig {

    // ==========================================
    // CLAVE SECRETA JWT
    // ==========================================

    @Bean
    public SecretKey jwtSecretKey(
            @Value("${sportx.jwt.secret}") String secret) {

        return new SecretKeySpec(claveDe(secret), "HmacSHA256");
    }

    /**
     * Acepta una clave Base64 de 32 bytes o más, o bien un texto de 32 caracteres
     * o más (como los que generan los servicios en la nube), del que se deriva
     * una clave de 256 bits con SHA-256.
     */
    static byte[] claveDe(String secret) {

        if (secret == null || secret.isBlank()) {
            throw new IllegalArgumentException("Falta la clave JWT (SPORTX_JWT_SECRET)");
        }

        try {
            byte[] bytes = Base64.getDecoder().decode(secret.trim());
            if (bytes.length >= 32) {
                return bytes;
            }
        } catch (IllegalArgumentException noEsBase64) {
            // se intenta como texto
        }

        if (secret.trim().length() < 32) {
            throw new IllegalArgumentException(
                "La clave JWT debe tener al menos 256 bits"
            );
        }

        try {
            return java.security.MessageDigest.getInstance("SHA-256")
                .digest(secret.trim().getBytes(java.nio.charset.StandardCharsets.UTF_8));
        } catch (java.security.NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }

    // ==========================================
    // GENERADOR DE TOKENS JWT
    // ==========================================

    @Bean
    public JwtEncoder jwtEncoder(SecretKey jwtSecretKey) {

        return new NimbusJwtEncoder(
            new ImmutableSecret<>(jwtSecretKey)
        );
    }

    // ==========================================
    // DECODIFICADOR Y VALIDACIÓN JWT
    // ==========================================

    @Bean
    public JwtDecoder jwtDecoder(
            SecretKey jwtSecretKey,
            UsuarioJwtValidator usuarioJwtValidator) {

        NimbusJwtDecoder decoder = NimbusJwtDecoder
            .withSecretKey(jwtSecretKey)
            .macAlgorithm(MacAlgorithm.HS256)
            .build();

        // VALIDAR EMISOR SIN CONVERTIRLO A URI
        OAuth2TokenValidator<Jwt> emisorValidator = jwt -> {

            String issuer = jwt.getClaimAsString("iss");

            if (!"sportx-chile".equals(issuer)) {

                return OAuth2TokenValidatorResult.failure(
                    new OAuth2Error(
                        "invalid_token",
                        "Emisor JWT no válido",
                        null
                    )
                );
            }

            return OAuth2TokenValidatorResult.success();
        };

        // UN REFRESH TOKEN NO SIRVE COMO CREDENCIAL DE ACCESO
        OAuth2TokenValidator<Jwt> tipoAccessValidator = jwt ->
            "refresh".equals(jwt.getClaimAsString("tipo"))
                ? OAuth2TokenValidatorResult.failure(
                    new OAuth2Error("invalid_token", "Un refresh token no da acceso a la API", null))
                : OAuth2TokenValidatorResult.success();

        // VALIDACIONES DE SEGURIDAD
        decoder.setJwtValidator(
            new DelegatingOAuth2TokenValidator<>(
                JwtValidators.createDefault(),
                emisorValidator,
                tipoAccessValidator,
                usuarioJwtValidator
            )
        );

        return decoder;
    }
}
