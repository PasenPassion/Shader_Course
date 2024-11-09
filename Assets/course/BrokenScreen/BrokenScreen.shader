Shader "Course/BrokenScreen"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" { }
        _BrokenNormalMap ("Broken Normal Map", 2D) = "bump" { }
        _BrokenScale ("Broken Scale", Range(0, 1)) = 0.5
    }
    SubShader
    {
        LOD 100

        Pass
        {
            Tags { "RenderType" = "ForwardBase" }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"
            #include"Lighting.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float4 texcoord : TEXCOORD0;
            };

            struct v2f
            {
                float4 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
                float4 screenPos : TEXCOORD1;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            sampler2D _BrokenNormalMap;
            float4 _BrokenNormalMap_ST;
            float _BrokenScale;

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);

                o.uv.xy = TRANSFORM_TEX(v.texcoord, _MainTex);
                o.uv.zw = TRANSFORM_TEX(v.texcoord, _BrokenNormalMap);
                o.screenPos = ComputeScreenPos(o.pos);
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                fixed4 packNormal = tex2D(_BrokenNormalMap, i.uv.zw);
                fixed3 tangentNormal = UnpackNormal(packNormal);
                tangentNormal.xy *= _BrokenScale;
                float2 offset = tangentNormal.xy;
                //float2 screenUV = i.screenPos.xy / (i.screenPos.w + 0.0000001);
                fixed3 col = tex2D(_MainTex, /*screenUV*/   i.uv.xy + offset).rgb;
                //调整饱和度
                fixed luminance = (col.r + col.g + col.b) / 3;
                fixed3 finalCol = lerp(fixed3(luminance, luminance, luminance), col, 0.25);


                return fixed4(finalCol, 1);
            }
            ENDCG
        }
    }
}