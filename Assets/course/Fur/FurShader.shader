Shader "Course/FurShader"
{
    Properties
    {
        _Color ("Color", Color) = (1, 1, 1, 1)
        _SpecularColor ("Specular Color", Color) = (1, 1, 1, 1)
        _Shininess ("Shininess", Range(0.01, 100)) = 20

        _MainTex ("Main Texture", 2D) = "white" { }
        _FurTex ("Fur Texture", 2D) = "white" { }//噪声纹理

        _FurLength ("Fur Length", Range(0, 1)) = 0.5
        _FurDensity ("Fur Density", Range(0, 2)) = 0.5//控制毛发的长短变化
        _FurThinness ("Fur Thinness", Range(0.01, 20)) = 0.5//毛发粗细程度
        _FurShading ("Fur Shading", Range(0, 1)) = 0.5//着色

        _ForceGlobal ("Force Global", Vector) = (0, 0, 0, 0)
        _ForceLocal ("Force Local", Vector) = (0, 0, 0, 0)

        _RimColor ("Rim Color", Color) = (1, 1, 1, 1)//边缘颜色
        _RimPower ("Rim Power", Range(0, 8)) = 3
    }
    Category
    {
        Tags { "RenderType" = "Transparent" "IgnoreProjector" = "True" "Queue" = "Transparent" }
        
        Cull Off
        ZWrite On
        Blend SrcAlpha OneMinusSrcAlpha

        SubShader
        {
            Pass
            {
                //表面
                CGPROGRAM
                #pragma vertex vert_surf
                #pragma fragment frag_surf

                #define FUR_STEP 0.00//当前层数/总层数，层数越多毛发越精细
                #include "FurPass.cginc"//用于重复调用
                ENDCG
            }
            //不同壳层（毛发）
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.05
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.10
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.15
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.20
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.25
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.30
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.35
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.40
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.45
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.50
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.55
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.60
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.65
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.70
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.75
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.80
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.85
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.90
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 0.95
                #include "FurPass.cginc"
                ENDCG
            }
            Pass
            {
                CGPROGRAM
                #pragma vertex vert_base
                #pragma fragment frag_base

                #define FUR_STEP 1.00
                #include "FurPass.cginc"
                ENDCG
            }
        }
    }
}