Shader "Course/Vine_Code" {
    Properties {
        _MainTex ("Texture", 2D) = "white" { }
        _Grow ("Grow", Range(-2, 2)) = 0
        _GrowMin ("Grow Min", Range(0, 1)) = 0
        _GrowMax ("Grow Max", Range(0, 1.5)) = 1
        _EndMin ("End Min", Range(0, 1)) = 0
        _EndMax ("End Max", Range(0, 1.5)) = 1
        _Expand ("Expand", float) = 0
        _Scale ("Scale", float) = 1
    }
    SubShader {
        Tags { "RenderType" = "Opaque" }
        LOD 100

        Pass {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct appdata {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD0;
                float3 normal : NORMAL;
            };

            struct v2f {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float _Grow;
            float _GrowMin;
            float _GrowMax;
            float _EndMin;
            float _EndMax;
            float _Expand;
            float _Scale;

            v2f vert(appdata v) {
                v2f o;
                float weight_expand = smoothstep(_GrowMin, _GrowMax, (v.texcoord.y - _Grow));
                float weight_end = smoothstep(_EndMin, _EndMax, v.texcoord.y);
                float weght_combined = max(weight_expand, weight_end);
                float3 vertex_offset = weght_combined * 0.01f * _Expand * v.normal;
                float3 vertex_scale = v.normal * _Scale * 0.01f;
                float3 final_vertex_offset = vertex_offset +vertex_scale;
                v.vertex.xyz += final_vertex_offset;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.texcoord, _MainTex);
                return o;
            }

            fixed4 frag(v2f i) : SV_Target {
                clip(1.0 - (i.uv.y - _Grow));
                fixed4 col = tex2D(_MainTex, i.uv);
                return col;
            }
            ENDCG
        }
    }
}