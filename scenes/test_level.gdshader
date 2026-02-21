shader_type spatial;
render_mode unshaded;

uniform sampler2D base_tex : source_color; // твоя PS1-текстура
uniform sampler2D noise_tex1;             // первый шум (мелкое зерно/грязь)
uniform sampler2D noise_tex2;             // второй шум (крупные пятна/гранж)

uniform float uv_scale = 4.0;             // тайлинг базовой текстуры

uniform float noise1_strength : hint_range(0.0, 1.0) = 0.2;
uniform float noise1_scale = 4.0;         // частота первого шума

uniform float noise2_strength : hint_range(0.0, 1.0) = 0.3;
uniform float noise2_scale = 1.5;         // частота второго шума

void fragment() {
    // Тайлим базовую текстуру
    vec2 tiled_uv = UV * uv_scale;
    vec4 base_col = texture(base_tex, tiled_uv);

    // Шум 1 — мелкий (умножаем, как зерно/шероховатость)
    vec2 n1_uv = UV * noise1_scale;
    float n1 = texture(noise_tex1, n1_uv).r * 2.0 - 1.0; // [-1;1]
    vec3 col_with_n1 = base_col.rgb * (1.0 + n1 * noise1_strength);

    // Шум 2 — крупный (гранж/пятна, можно использовать как затемнение)
    vec2 n2_uv = UV * noise2_scale;
    float n2 = texture(noise_tex2, n2_uv).r;             // [0;1]
    // Сделаем из него коэффициент затемнения: ближе к 0 — темнее
    float mask2 = mix(1.0 - noise2_strength, 1.0, n2);
    vec3 col_with_n1_n2 = col_with_n1 * mask2;

    ALBEDO = clamp(col_with_n1_n2, 0.0, 1.0);
    ALPHA  = base_col.a;
}
