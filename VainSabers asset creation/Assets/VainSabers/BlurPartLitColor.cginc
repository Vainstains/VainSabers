#include "UnityCG.cginc"
#include "BlurPart.cginc"

float _SpecularStrength;
float _SpecularPower;
float _Metallic;
float _Smoothness;
float _ColorBoost;

float _FresnelPower;
float _FresnelStrength;
float4 _RimColor;

samplerCUBE _FresnelCubemap;
float _CubemapStrength;
float _CubemapRotation;

struct appdata
{
    float4 vertex : POSITION;
    float3 normal : NORMAL;
    float4 color : COLOR;
    float2 uv : TEXCOORD0;
};

float3 rotateAroundY(float3 dir, float angle)
{
    float rad = angle * UNITY_PI / 180.0;
    float s, c;
    sincos(rad, s, c);
    return float3(
        dir.x * c - dir.z * s,
        dir.y,
        dir.x * s + dir.z * c
    );
}

fixed4 frag(v2f i) : SV_Target
{
    UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
    SaberFragVariables vars = GetCommonSaberVars(i);

    float3 N = normalize(vars.normal);
    float3 V = normalize(vars.viewDir);
    float3 L = normalize(float3(0,1,0));

    float diffuseStrength = 1.0 - _Metallic * 0.9;
    float specStrength = lerp(_SpecularStrength, 1.0, _Metallic);
    float shininess = lerp(_SpecularPower, 512.0, _Smoothness);

    float NdotL = saturate(dot(N,L) * 0.4 + 0.6);
    float3 diffuse = vars.color * NdotL * NdotL * diffuseStrength;

    float3 H = normalize(L + V);
    float spec = pow(saturate(dot(N,H)), shininess) * specStrength;


    float fresnel = 1.0 - saturate(dot(N, V));
    fresnel = pow(fresnel, _FresnelPower);
    float3 reflectDir = reflect(-V, N);
    reflectDir = rotateAroundY(reflectDir, _CubemapRotation);

    float4 cubemap = texCUBE(_FresnelCubemap, reflectDir);
    float3 rimLight = fresnel * _FresnelStrength * _RimColor.rgb;
    float3 cubemapEffect = cubemap.rgb * _CubemapStrength * sqrt(fresnel) * lerp(0.2, 1.0, _Metallic);

    float3 rimFinal = rimLight + cubemapEffect;
    float3 rgb = (diffuse + spec + rimFinal) * _ColorBoost * max(0.0, vars.rimFactor);

    float alpha = vars.alpha;

    alpha = saturate(alpha);

    return float4(rgb, alpha);
}
