package sportx_api.dto;

/**
 * Respuesta de login, registro y renovación de sesión.
 * token: access token (Bearer) de corta duración.
 * refreshToken: permite pedir un access token nuevo sin volver a iniciar sesión.
 * expiraEn: segundos de vigencia del access token.
 */
public record AuthResponse(

    Long id,
    String nombre,
    String apellidos,
    String email,
    String rol,
    String token,
    String refreshToken,
    Long expiraEn

) {
}
