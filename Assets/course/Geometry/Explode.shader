Shader "Course/Explode" {
    Properties {
        _MainTex ("Texture", 2D) = "white" { }
        _TAmount ("T Amount", Float) = 0.5
        _DeadDir ("Dead Direction", Vector) = (1, 1, 1, 1)//调整飘离方向

    }
    SubShader {
        Tags { "RenderType" = "Opaque" }
        LOD 100

        Pass {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma geometry geom
            #include "UnityCG.cginc"

            struct appdata {
                float2 uv : TEXCOORD0;
                float4 vertex : POSITION;
            };

            struct v2g {
                float2 uv : TEXCOORD0;
                float4 vertex : POSITION;
            };

            struct g2f {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
            };
            sampler2D _MainTex;
            float4 _MainTex_ST;
            float _TAmount;
            float4 _DeadDir;

            v2g vert(appdata v) {
                v2g o;
                //先不变换到裁剪空间
                o.vertex = v.vertex;
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                return o;
            }

            //计算顶点飘离后的坐标
            float4 explode(float4 position, float3 normal) {
                //位移公式，s=s0+1/2at^2
                float3 S = 0.5 * 3 * _TAmount * _TAmount * (_DeadDir.xyz + normal);
                return position + float4(S, 0);
            }

            [maxvertexcount(3)]
            void geom(triangle v2g IN[3], inout TriangleStream<g2f> triStream) {
                //获得三角形的两条边向量
                float3 v1 = IN[0].vertex - IN[1].vertex;
                float3 v2 = IN[1].vertex - IN[2].vertex;
                //两条边叉乘得到单位法向量
                float3 norm = normalize(cross(v1, v2));
                for (int i = 0; i < 3; i++) {
                    g2f o;
                    o.vertex = explode(IN[i].vertex, norm);
                    //切换到裁剪空间
                    o.vertex = UnityObjectToClipPos(o.vertex);
                    o.uv = IN[i].uv;
                    //将变换后的顶点插入流
                    triStream.Append(o);
                }
                triStream.RestartStrip();
            }

            ////更稀碎一点的几何着色器
            //[maxvertexcount(1)]
            //void geom(triangle v2g IN[3], inout PointStream<g2f> pointStream) {
            //    g2f o;
            //    //获得三角形的两条边向量
            //    float3 v1 = IN[1].vertex - IN[0].vertex;
            //    float3 v2 = IN[2].vertex - IN[0].vertex;
            //    //两条边叉乘得到法向量
            //    float3 norm = normalize(cross(v1, v2));
            //    o.vertex = explode(IN[0].vertex, norm);
            //    o.vertex = UnityObjectToClipPos(o.vertex);
            //    o.uv = (IN[0].uv + IN[1].uv + IN[2].uv) / 3;
            ////三角形湮灭成一个顶点插入流
            //    pointStream.Append(o);
            //}

            fixed4 frag(g2f i) : SV_Target {
                fixed4 col = tex2D(_MainTex, i.uv);
                return col;
            }
            ENDCG
        }
    }
}