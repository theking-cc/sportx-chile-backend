package sportx_api.security;

import java.time.Instant;
import java.time.temporal.ChronoUnit;

import javax.crypto.SecretKey;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.stereotype.Service;

import sportx_api.model.Usuario;

/**
 * Genera y valida los tokens de la sesión.
 *  - Access token: corta duración (60 min por defecto). Se envía en cada petición
 *    en el encabezado Authorization: Bearer.
 *  - Refresh token: larga duración (7 días por defecto). Solo sirve para pedir un
 *    access token nuevo en POST /api/v1/auth/refresh; la API lo rechaza como
 *    credencial de acceso gracias al claim "tipo".
 */
@Service
public class JwtService {

    public static final String EMISOR = "sportx-chile";
    public static final String CLAIM_TIPO = "tipo";
    public static final String TIPO_ACCESS = "access";
    public static final String TIPO_REFRESH = "refresh";

    private final JwtEncoder jwtEncoder;
    private final NimbusJwtDecoder refreshDecoder;
    private final long expirationMinutes;
    private final long refreshExpirationDays;

    public JwtService(
            JwtEncoder jwtEncoder,
            SecretKey jwtSecretKey,
            @Value("${sportx.jwt.expiration-minutes:60}")
            long expirationMinutes,
            @Value("${sportx.jwt.refresh-expiration-days:7}")
            long refreshExpirationDays) {

        this.jwtEncoder = jwtEncoder;
        this.expirationMinutes = expirationMinutes;
        this.refreshExpirationDays = refreshExpirationDays;

        // DECODIFICADOR EXCLUSIVO PARA REFRESH TOKENS
        this.refreshDecoder = NimbusJwtDecoder
            .withSecretKey(jwtSecretKey)
            .macAlgorithm(MacAlgorithm.HS256)
            .build();

        this.refreshDecoder.setJwtValidator(
            new DelegatingOAuth2TokenValidator<>(
                JwtValidators.createDefault(),
                jwt -> EMISOR.equals(jwt.getClaimAsString("iss"))
                    && TIPO_REFRESH.equals(jwt.getClaimAsString(CLAIM_TIPO))
                        ? OAuth2TokenValidatorResult.success()
                        : OAuth2TokenValidatorResult.failure(
                            new OAuth2Error("invalid_token", "No es un refresh token válido", null))
            )
        );
    }

    // GENERAR ACCESS TOKEN (credencial para la API)
    public String generarToken(Usuario usuario) {

        Instant ahora = Instant.now();

        JwtClaimsSet claims = JwtClaimsSet.builder()
            .issuer(EMISOR)
            .issuedAt(ahora)
            .expiresAt(ahora.plus(expirationMinutes, ChronoUnit.MINUTES))
            .subject(usuario.getId().toString())
            .claim("email", usuario.getEmail())
            .claim("rol", usuario.getRol().getNombre())
            .claim(CLAIM_TIPO, TIPO_ACCESS)
            .build();

        return firmar(claims);
    }

    // GENERAR REFRESH TOKEN (solo para renovar la sesión)
    public String generarRefreshToken(Usuario usuario) {

        Instant ahora = Instant.now();

        JwtClaimsSet claims = JwtClaimsSet.builder()
            .issuer(EMISOR)
            .issuedAt(ahora)
            .expiresAt(ahora.plus(refreshExpirationDays, ChronoUnit.DAYS))
            .subject(usuario.getId().toString())
            .claim(CLAIM_TIPO, TIPO_REFRESH)
            .build();

        return firmar(claims);
    }

    /**
     * Verifica firma, emisor, vencimiento y tipo del refresh token.
     * Devuelve el id del usuario o lanza JwtException si no es válido.
     */
    public Long validarRefreshToken(String refreshToken) {

        Jwt jwt = refreshDecoder.decode(refreshToken);

        try {
            return Long.valueOf(jwt.getSubject());
        } catch (NumberFormatException ex) {
            throw new JwtException("El refresh token no contiene un usuario válido");
        }
    }

    public long getExpirationSeconds() {
        return expirationMinutes * 60;
    }

    private String firmar(JwtClaimsSet claims) {

        JwsHeader header = JwsHeader.with(MacAlgorithm.HS256).build();

        return jwtEncoder.encode(
            JwtEncoderParameters.from(header, claims)
        ).getTokenValue();
    }
}
