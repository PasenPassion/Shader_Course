Shader "Course/Toon"
{
    Properties
    {
        _BaseMap ("Base Map", 2D) = "white" { }
        _SSSMap ("SSS Map", 2D) = "black" { }
        _ILMMap ("ILM Map", 2D) = "grey" { }
        _DetailMap ("Detail Map", 2D) = "white" { }
        _Threshhold ("Threshhold", Range(0, 1)) = 0.5//明暗交界的阈值
        _Hardness ("Hardness", float) = 20
        _SpecSize ("Spec Size", Range(0, 1)) = 0.5//高光区域大小
        _SpecColor ("Spec Color", Color) = (1, 1, 1, 1)
        _OutlineWidth ("Outline Width", Range(0, 10)) = 7//外描线宽度
        _OutlineColor ("Outline Color", Color) = (0, 0, 0, 1)
        _OutlineZbias ("Outline Zbias", float) = -10
    }
    SubShader
    {
        Tags { "LightMode" = "ForwardBase" }
        LOD 100

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fwdbase
            #include "UnityCG.cginc"
            #include "AutoLight.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord0 : TEXCOORD0;
                float2 texcoord1 : TEXCOORD1;//第二套uv
                float3 normal : NORMAL;
                float4 color : COLOR;
            };

            struct v2f
            {
                float4 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
                float3 pos_world : TEXCOORD1;
                float3 normal_world : TEXCOORD2;
                float4 vertex_color : TEXCOORD3;
            };

            sampler2D _BaseMap;
            sampler2D _SSSMap;
            sampler2D _ILMMap;
            sampler2D _DetailMap;
            float _Threshhold;
            float _Hardness;
            float _SpecSize;
            fixed4 _SpecColor;

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = float4(v.texcoord0, v.texcoord1);
                o.pos_world = mul(unity_ObjectToWorld, v.vertex).xyz;
                o.normal_world = mul((float3x3)unity_ObjectToWorld, v.normal).xyz;
                o.vertex_color = v.color;
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                half2 uv1 = i.uv.xy;
                half2 uv2 = i.uv.zw;

                float3 normal_dir = normalize(i.normal_world);
                float3 light_dir = normalize(_WorldSpaceLightPos0.xyz);
                float3 view_dir = normalize(_WorldSpaceCameraPos.xyz - i.pos_world);

                //亮部贴图
                half4 basemap = tex2D(_BaseMap, uv1);
                half3 base_color = basemap.rgb;
                //暗部贴图
                half4 sssmap = tex2D(_SSSMap, uv1);
                half3 sss_color = sssmap.rgb;
                //ilm贴图各个通道的含义
                half4 ilmmap = tex2D(_ILMMap, uv1);
                half spec_intensity = ilmmap.r;//高光强度
                half diffu_offset = ilmmap.g * 2 - 1;//光照偏移，0~1转到-1~1范围
                half spec_size = ilmmap.b;//高光区域大小
                half inner_line = ilmmap.a;//内描线

                half ao = i.vertex_color.r;//环境光遮蔽

                //漫反射
                half NdotL = dot(normal_dir, light_dir);
                half half_lambert = (NdotL + 1) * 0.5;//半兰伯特值，0-1，越接近1越亮，越接近0越暗
                half diffuse_term = half_lambert * ao + diffu_offset;
                half color_level = saturate((diffuse_term - _Threshhold) * _Hardness);//色阶化，_Hardness越大越接近0 1分布，越生硬
                half3 final_diffuse = lerp(sss_color, base_color, color_level);//返回a+(b-a)*t，插值过渡
                //fixed3 color = color_level > _Threshhold ? base_color : sss_color;

                //高光
                half NdotV = dot(normal_dir, view_dir);
                half spec_term = NdotV * ao + diffu_offset;
                spec_term = half_lambert * 0.9 + spec_term * 0.1;
                half toon_spec = saturate((spec_term - (1 - spec_size * _SpecSize)) * 500);
                half3 spec_color = lerp(_SpecColor, base_color, 0.5);//颜色中和
                //half3 spec_color = (_SpecColor + base_color) * 0.5;
                half3 final_spec = spec_color * spec_intensity * toon_spec;

                //内描线
                half3 inner_line_color = lerp(base_color * 0.5, float3(1, 1, 1), inner_line);
                half4 detailmap = tex2D(_DetailMap, uv2);//细节贴图要用第二套uv
                half3 detail_color = detailmap.rgb;
                detail_color = lerp(detail_color, base_color, 0.5);//颜色中和
                half3 final_line = inner_line_color * inner_line_color * detail_color;//加深，丰富细节

                //最终颜色
                half3 final_color = (final_diffuse + final_spec) * final_line;//无高光部分为黑色，高光值可以直接相加；无描线部分为白色，描线结果需和着色结果相乘
                return fixed4(final_color, 1);
            }
            ENDCG
        }
        //外描线
        Pass
        {
            Cull Front
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #include "UnityCG.cginc"
            #include "AutoLight.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord0 : TEXCOORD0;
                float3 normal : NORMAL;
                float4 color : COLOR;

            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;

            };

            sampler2D _BaseMap;
            sampler2D _SSSMap;
            sampler2D _ILMMap;
            float _OutlineWidth;
            fixed4 _OutlineColor;
            float _OutlineZbias;

            v2f vert(appdata v)
            {
                v2f o;
                o.uv = v.texcoord0;
                //视图空间下的顶点位置
                float3 pos_view = UnityObjectToViewPos(v.vertex);

                float3 normal_world = UnityObjectToWorldNormal(v.normal);
                //视图空间下的法线方向
                float3 Outline_dir = normalize(mul(UNITY_MATRIX_V, float4(normal_world, 0)).xyz);
                //通过顶点色的B通道控制Z-Bias，决定描边的可见程度
                Outline_dir.z = _OutlineZbias * (1 - v.color.b);
                //向法线方向膨胀，同时通过顶点色的A通道控制描边线条的粗细
                pos_view += Outline_dir * _OutlineWidth * 0.001 * v.color.a;
                //转到投影空间
                o.pos = mul(UNITY_MATRIX_P, float4(pos_view, 1));
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                float3 basecolor = tex2D(_BaseMap, i.uv).xyz;
                half maxComponent = max(max(basecolor.r, basecolor.g), basecolor.b) - 0.004;
                half3 saturatedColor = step(maxComponent.rrr, basecolor) * basecolor;
                saturatedColor = lerp(basecolor, saturatedColor, 0.6);
                half3 outlineColor = basecolor * _OutlineColor.rgb * saturatedColor * 0.8;
                return fixed4(outlineColor, 1);
            }
            ENDCG
        }
    }
}