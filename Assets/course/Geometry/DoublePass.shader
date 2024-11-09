//TODO: 每次恢复原状时立方体的位置偏移也需要重置
//TODO: 有些模型会从下到上溶解
Shader "Course/DoublePass"
{
    Properties
    {
        _Diffuse ("Diffuse", Color) = (1, 1, 1, 1)
        _DissolveColor ("Dissolve Color", Color) = (1, 1, 1, 1)//白色
        _MainTex ("Base 2D", 2D) = "white" { }
        _ColorFactor ("Color Factor", Range(0, 1)) = 0.7
        _DissolveThreshold ("Dissolve Threshold", Float) = 0
        _BoxScale ("Box Scale", Range(0, 1)) = 0.001
        _BoxColor ("Box Color", Color) = (1, 1, 1, 1)
        _Alpha ("Alpha", Range(0, 1)) = 1
    }
    SubShader
    {
        //基于自身坐标溶解边缘部分
        Tags { "RenderType" = "Opaque" }

        Pass
        {
            Cull Off
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include"lighting.cginc"
            uniform fixed4 _Diffuse;
            uniform fixed4 _DissolveColor;
            uniform sampler2D _MainTex;
            uniform float4 _MainTex_ST;
            uniform float _ColorFactor;
            uniform float _DissolveThreshold;

            struct v2f
            {
                float4 pos : SV_POSITION;
                float3 worldNormal : TEXCOORD0;
                float2 uv : TEXCOORD1;
                float4 objPos : TEXCOORD2;
            };

            v2f vert(appdata_base v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                //将模型空间的法线转到世界空间
                o.worldNormal = mul(float4(v.normal, 0), unity_WorldToObject).xyz;
                //o.worldNormal = mul(v.normal, (float3x3)unity_WorldToObject);
                //o.worldNormal = mul((float3x3)unity_ObjectToWorld, v.normal);
                //o.worldNormal = UnityObjectToWorldNormal(v.normal);

                o.uv = TRANSFORM_TEX(v.texcoord, _MainTex);
                //保存模型坐标下的顶点位置
                o.objPos = v.vertex;
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                //从上到下溶解
                float factor = _DissolveThreshold - i.objPos.y;
                clip(factor);

                fixed3 worldNormal = normalize(i.worldNormal);
                //灯光方向
                fixed3 worldLightDir = normalize(_WorldSpaceLightPos0.xyz);
                //兰伯特光照模型，转换到0~1的范围
                fixed3 lambert = saturate(dot(worldNormal, worldLightDir));
                //计算漫反射
                fixed3 diffuse = lambert * _LightColor0.xyz * _Diffuse.xyz;
                //与环境光结合
                fixed3 albedo = diffuse + UNITY_LIGHTMODEL_AMBIENT.xyz;
                fixed3 color = tex2D(_MainTex, i.uv).rgb * albedo;

                if (factor < _ColorFactor)
                {
                    return _DissolveColor;
                }
                return fixed4(color, 1);
            }

            ENDCG
        }
        //绘制立方体四散开来的效果
        Tags { "RenderType" = "Transparent" "Queue" = "Transparent" }
        Pass
        {
            Blend SrcAlpha OneMinusSrcAlpha
            Cull Off

            CGPROGRAM
            #pragma target 4.0
            #pragma vertex vert
            #pragma geometry geom
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct v2g
            {
                float2 uv : TEXCOORD0;
                float4 vertex : POSITION;
            };

            struct g2f
            {
                float4 vertex : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float _BoxScale;
            fixed4 _BoxColor;
            float _ColorFactor;
            float _DissolveThreshold;
            float _Alpha;

            v2g vert(appdata v)
            {
                v2g o;
                //顶点暂时不切换到裁剪空间
                o.vertex = v.vertex;
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                return o;
            }

            //宏定义，顶点切换到裁剪空间，"\"断句
            #define ADD_VERT(v)\
            o.vertex = UnityObjectToClipPos(v); \
            TriStream.Append(o);

            //宏定义，三角形顶点添加到流中
            #define ADD_TRI(p0, p1, p2)\
            ADD_VERT(p0)\
            ADD_VERT(p1)\
            ADD_VERT(p2)\
            TriStream.RestartStrip();

            //立方体需36个顶点
            [maxvertexcount(36)]
            void geom(triangle v2g IN[3], inout TriangleStream<g2f> TriStream)
            {
                //重心坐标
                float4 barycenter = (IN[0].vertex + IN[1].vertex + IN[2].vertex) / 3;
                float2 uv = (IN[0].uv + IN[1].uv + IN[2].uv) / 3;
                float3 edgeA = IN[1].vertex.xyz - IN[0].vertex.xyz;
                float3 edgeB = IN[2].vertex.xyz - IN[0].vertex.xyz;
                float3 normal = normalize(cross(edgeA, edgeB));
                float factor = _DissolveThreshold - barycenter.y;

                if (factor < _ColorFactor)
                {
                    //一个单纯为调效果而设置的公式，可以根据需要调整
                    //碎块位置偏移
                    barycenter.xyz += normal * (_Time.y * 0.05f - 0.02f);

                    g2f o;
                    o.uv = uv;
                    float scale = _BoxScale;

                    float4 v0 = float4(1, 1, 1, 1) * scale + float4(barycenter.xyz, 0);
                    float4 v1 = float4(1, 1, -1, 1) * scale + float4(barycenter.xyz, 0);
                    float4 v2 = float4(1, -1, 1, 1) * scale + float4(barycenter.xyz, 0);
                    float4 v3 = float4(1, -1, -1, 1) * scale + float4(barycenter.xyz, 0);
                    float4 v4 = float4(-1, 1, 1, 1) * scale + float4(barycenter.xyz, 0);
                    float4 v5 = float4(-1, 1, -1, 1) * scale + float4(barycenter.xyz, 0);
                    float4 v6 = float4(-1, -1, 1, 1) * scale + float4(barycenter.xyz, 0);
                    float4 v7 = float4(-1, -1, -1, 1) * scale + float4(barycenter.xyz, 0);
                    
                    
                    ADD_TRI(v0, v2, v3);
                    ADD_TRI(v3, v1, v0);
                    ADD_TRI(v5, v7, v6);
                    ADD_TRI(v6, v4, v5);
                    
                    ADD_TRI(v4, v0, v1);
                    ADD_TRI(v1, v5, v4);
                    ADD_TRI(v7, v3, v2);
                    ADD_TRI(v2, v6, v7);
                    
                    ADD_TRI(v6, v2, v0);
                    ADD_TRI(v0, v4, v6);
                    ADD_TRI(v5, v1, v3);
                    ADD_TRI(v3, v7, v5);
                }
            }
            fixed4 frag(g2f i) : SV_Target
            {
                fixed4 col = _BoxColor;
                col.a = _Alpha;
                return col;
            }
            ENDCG
        }
    }
}