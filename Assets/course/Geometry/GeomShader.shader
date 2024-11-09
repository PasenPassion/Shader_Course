Shader "Course/GeomShader" {
    Properties {
        _MainTex ("Texture", 2D) = "white" { }
        _ExtrusionFactor ("Extrusion Factor", float) = 0
    }
    SubShader {
        Tags { "RenderType" = "Opaque" }
        LOD 100

        Pass {
            CGPROGRAM
            #pragma target 4.0
            #pragma vertex vert
            //声明几何着色器函数
            #pragma geometry geom
            #pragma fragment frag
            #pragma multi_compile_fog

            #include "UnityCG.cginc"

            struct appdata {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float3 normal : NORMAL;
            };

            struct v2g {
                float4 vertex : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 normal : NORMAL;
            };

            struct g2f {
                float2 uv : TEXCOORD0;
                UNITY_FOG_COORDS(1)
                float4 vertex : SV_POSITION;
                float4 color : COLOR;
            };
            sampler2D _MainTex;
            float4 _MainTex_ST;
            float _ExtrusionFactor;

            v2g vert(appdata v) {
                v2g o;
                o.vertex = v.vertex;
                o.uv = v.uv;
                o.normal = v.normal;
                return o;
            }

            //几何着色器（位于顶点着色器和片元着色器之间的可选项）
            [maxvertexcount(9)]//几何着色器会增加的顶点的最大数量
            void geom(triangle v2g IN[3], inout TriangleStream<g2f> triStream) {
                g2f o;
                //重心坐标
                float4 barycenter = (IN[0].vertex + IN[1].vertex + IN[2].vertex) / 3;
                float3 normal = (IN[0].normal + IN[1].normal + IN[2].normal) / 3;
                for (int i = 0; i < 3; i++) {
                    //获得下一个顶点的索引
                    int next = (i + 1) % 3;
                    //将转换为裁剪空间的g2f结构体添加到三角形流中
                    o.vertex = UnityObjectToClipPos(IN[i].vertex);
                    UNITY_TRANSFER_FOG(o, o.vertex);
                    o.uv = TRANSFORM_TEX(IN[i].uv, _MainTex);
                    o.color = float4(0, 0, 0, 1);//设置默认颜色为黑色
                    triStream.Append(o);

                    //将金字塔塔尖顶点的g2f结构体添加到三角形流中
                    o.vertex = UnityObjectToClipPos(barycenter + float4(normal, 0) * _ExtrusionFactor);
                    UNITY_TRANSFER_FOG(o, o.vertex);
                    o.uv = TRANSFORM_TEX(IN[i].uv, _MainTex);
                    o.color = float4(1, 1, 1, 1);//设置金字塔顶点的颜色为白色
                    triStream.Append(o);

                    //将下一个顶点的g2f结构体添加到三角形流中
                    o.vertex = UnityObjectToClipPos(IN[next].vertex);
                    UNITY_TRANSFER_FOG(o, o.vertex);
                    o.uv = TRANSFORM_TEX(IN[next].uv, _MainTex);
                    o.color = float4(0, 0, 0, 1);
                    triStream.Append(o);
                triStream.RestartStrip();
                }
                //重置输出流
            }

            fixed4 frag(g2f i) : SV_Target {
                fixed4 col = tex2D(_MainTex, i.uv);
                UNITY_APPLY_FOG(i.fogCoord, col);
                return col;
            }
            ENDCG
        }
    }
}