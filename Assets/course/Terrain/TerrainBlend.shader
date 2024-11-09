Shader "Course/TerrainBlend" {
    Properties {
        _SnowTex ("Snow Texture", 2D) = "white" { }
        _SoilTex ("Soil Texture", 2D) = "white" { }
        _GrassTex ("Grass Texture", 2D) = "white" { }
        _StoneTex ("Stone Texture", 2D) = "white" { }
        _ControlTex ("Control Texture", 2D) = "white" { }
    }
    SubShader {
        Tags { "RenderType" = "Opaque" }
        LOD 200

        Pass {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct appdata {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2f {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
            };

            sampler2D _SnowTex;
            sampler2D _SoilTex;
            sampler2D _GrassTex;
            sampler2D _StoneTex;
            sampler2D _ControlTex;

            v2f vert(appdata v) {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.uv;
                return o;
            }

            fixed4 frag(v2f i) : SV_Target {
                fixed4 control = tex2D(_ControlTex, i.uv);
                fixed4 snow = tex2D(_SnowTex, i.uv);
                fixed4 soil = tex2D(_SoilTex, i.uv);
                fixed4 grass = tex2D(_GrassTex, i.uv);
                fixed4 stone = tex2D(_StoneTex, i.uv);
                fixed4 blend1 = lerp(snow, soil, control.r);
                fixed4 blend2 = lerp(blend1, grass, control.g);
                fixed4 final_blend = lerp(blend2, stone, control.b);
                return final_blend;
            }
            ENDCG
        }
    }
    Fallback "Diffuse"
}