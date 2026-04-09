precision mediump float;

varying vec2 vTexCoord;
uniform sampler2D uTexture;
uniform float uOpacity;
uniform int uFilterType;

void main() {
    vec4 color = texture2D(uTexture, vTexCoord);
    
    // Apply filter if needed
    if (uFilterType == 1) {
        // Grayscale
        float gray = dot(color.rgb, vec3(0.299, 0.587, 0.114));
        color.rgb = vec3(gray);
    } else if (uFilterType == 2) {
        // Sepia
        float gray = dot(color.rgb, vec3(0.299, 0.587, 0.114));
        color.rgb = vec3(
            gray * 1.0,
            gray * 0.9,
            gray * 0.7
        );
    } else if (uFilterType == 3) {
        // Invert
        color.rgb = 1.0 - color.rgb;
    }
    
    gl_FragColor = vec4(color.rgb, color.a * uOpacity);
}