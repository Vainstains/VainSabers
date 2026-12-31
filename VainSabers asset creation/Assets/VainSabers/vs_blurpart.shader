// Upgrade NOTE: replaced '_Object2World' with 'unity_ObjectToWorld'

Shader "VainSabers/Blur Part"
{
	Properties
	{
		_Glow ("Glow", Range (0, 1)) = 0
	    _DepthOffset("Depth Offset", Float) = 0.0
		_ColorTex ("Color", 2D) = "white" {}
		_GlowTex ("Glow Texture", 2D) = "white" {}
		_ColorTexAtlasCount ("Color Atlas Count", Vector) = (1,1,0,0)
		_ColorTexAtlasSpeedFlip ("Color Atlas Speed+Flips", Vector) = (1,0,0,0)
		_GlowTexAtlasCount ("Glow Atlas Count", Vector) = (1,1,0,0)
		_GlowTexAtlasSpeedFlip ("Glow Atlas Speed+Flips", Vector) = (1,0,0,0)
	}
	SubShader
	{
        // URP treats the first untagged pass as SRPDefaultUnlit.
		Pass {
            Name "DepthPrepass"
            Cull Back
            ZWrite On
            ZTest LEqual
            ColorMask 0
        
            CGPROGRAM
            #pragma multi_compile_instancing
            #pragma fragment frag
            #pragma multi_compile _ _DISABLE_DEPTH_PREPASS
            #pragma multi_compile __ _GEOMETRY_SPRITE _GEOMETRY_OBJ
            #include "UnityCG.cginc"
            #include "BlurPart.cginc"
        
            fixed4 frag(v2f i) : SV_Target
            {
#if defined(_DISABLE_DEPTH_PREPASS)
                discard;
                return 0;
#else
                // UNITY_SETUP_STEREO_EYE_INDEX_POST_VERTEX(i);
                SaberFragVariables vars = GetCommonSaberVars(i);
                if(vars.alpha > 0.999)
                    return 1; // color ignored, depth written
                discard;
                return 0;
#endif
            }
            ENDCG 
        }
		Tags { "Queue"="Transparent+100" "IgnoreProjector"="True" "RenderType"="Transparent" "PreviewType"="Plane" }
        Pass
        {
            Name "URPColor"
            Tags { "LightMode" = "UniversalForward" }
            Cull Back
            ZWrite Off
            ZTest LEqual
            Blend SrcAlpha OneMinusSrcAlpha
            ColorMask RGB
            CGPROGRAM
            #pragma fragment frag
            #pragma multi_compile __ _GEOMETRY_SPRITE _GEOMETRY_OBJ
            #include "BlurPartColor.cginc"
            ENDCG
        }
        Pass
        {
            Name "URPGlow"
            Tags { "LightMode" = "UniversalForwardOnly" }
            Cull Back
            ZWrite Off
            ZTest LEqual
            ColorMask A
            CGPROGRAM
            #pragma fragment frag
            #pragma multi_compile _ _DISABLE_GLOW_PASS
            #pragma multi_compile __ _GEOMETRY_SPRITE _GEOMETRY_OBJ
            #include "BlurPartGlow.cginc"
            ENDCG
        }

        // The built-in pipeline skips Universal passes. Reuse their programs here.
        Pass
        {
            Name "Color"
            Tags { "LightMode" = "Always" }
            Cull Back
            ZWrite Off
            ZTest LEqual
            Blend SrcAlpha OneMinusSrcAlpha
            ColorMask RGB
            CGPROGRAM
            #pragma fragment frag
            #pragma multi_compile __ _GEOMETRY_SPRITE _GEOMETRY_OBJ
            #include "BlurPartColor.cginc"
            ENDCG
        }
        Pass
        {
            Name "Glow"
            Tags { "LightMode" = "Always" }
            Cull Back
            ZWrite Off
            ZTest LEqual
            ColorMask A
            CGPROGRAM
            #pragma fragment frag
            #pragma multi_compile _ _DISABLE_GLOW_PASS
            #pragma multi_compile __ _GEOMETRY_SPRITE _GEOMETRY_OBJ
            #include "BlurPartGlow.cginc"
            ENDCG
        }
	}
}
