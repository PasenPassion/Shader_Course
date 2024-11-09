Shader "Course/Dragon"
{
    Properties
    {
        _DiffuseColor ("Diffuse Color", Color) = (1, 1, 1, 1)
        _AddColor ("Add Color", Color) = (1, 1, 1, 1)
        _Distort ("Distort", Range(0, 1)) = 0.5
        _Power ("Power", float) = 1
        _Scale ("Scale", float) = 1
        _EnvRotate ("Env Rotate", Range(0, 360)) = 0
        _Opacity ("Opacity", Range(0, 1)) = 1
        _ThicknessMap ("Thickness Map", 2D) = "white" { }
        _CubeMap ("Cube Map", Cube) = "white" { }
        _BaseLightColor ("Base Light Color", Color) = (1, 1, 1, 1)
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" }
        LOD 100

        Pass
        {
            Tags { "LightMode" = "ForwardBase" }
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fwdbase
            #include "UnityCG.cginc"
            #include "AutoLight.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD0;
                float3 normal : NORMAL;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
                float3 normal_world : TEXCOORD1;
                float3 pos_world : TEXCOORD2;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float4 _LightColor0;
            float _Distort;
            float _Power;
            float _Scale;
            sampler2D _ThicknessMap;
            samplerCUBE _CubeMap;
            float4 _CubeMap_HDR;
            float _EnvRotate;
            float4 _DiffuseColor;
            float4 _AddColor;
            float _Opacity;
            float4 _BaseLightColor;

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.texcoord;
                o.normal_world = normalize(mul(float4(v.normal, 0), unity_WorldToObject).xyz);
                o.pos_world = mul(unity_ObjectToWorld, v.vertex).xyz;
                return o;
            }

            half4 frag(v2f i) : SV_Target
            {
                float3 normal_dir = normalize(i.normal_world);
                float3 view_dir = normalize(_WorldSpaceCameraPos.xyz - i.pos_world);
                //_WorldSpaceLightPos0实际为平行光方向的反向
                float3 light_dir = normalize(_WorldSpaceLightPos0.xyz);

                //透射光
                float3 back_dir = -normalize(light_dir + normal_dir * _Distort);
                float VdotB = max(0, dot(view_dir, back_dir));
                float backlight_term = max(0, pow(VdotB, _Power)) * _Scale;
                float thickness = 1 - tex2D(_ThicknessMap, i.uv).r;
                //float NdotL = max(0, dot(normal_dir, light_dir));
                float3 backlight = backlight_term * _LightColor0.xyz * thickness * _BaseLightColor.xyz;

                //光泽反射
                float3 reflect_dir = reflect(-view_dir, normal_dir);
                float4 hdr_color = texCUBE(_CubeMap, reflect_dir);
                float3 env_color = DecodeHDR(hdr_color, _CubeMap_HDR);
                //旋转环境光
                float theta = _EnvRotate * UNITY_PI / 180;
                float2x2 m_rot = float2x2(cos(theta), -sin(theta), sin(theta), cos(theta));
                float2 dir_rot = mul(m_rot, reflect_dir.xz);
                reflect_dir = float3(dir_rot.x, reflect_dir.y, dir_rot.y);
                //环境光遮蔽
                float NdotV = max(0, dot(normal_dir, view_dir));
                float fresnel = 1 - NdotV;
                float3 final_env_color = env_color * fresnel;

                
                float diffuse_color = _DiffuseColor.rgb;//固有色
                float diffuse_term = max(0, dot(normal_dir, light_dir));
                float3 diffuse_light = diffuse_color * diffuse_term * _LightColor0.xyz;

                float sky_light = (dot(normal_dir, float3(0, 1, 0)) + 1) * 0.5;
                float3 sky_light_color = diffuse_color * sky_light;


                float3 final_color = diffuse_light + sky_light_color * _Opacity + backlight + final_env_color + _AddColor.rgb;
                return float4(final_color, 1);
            }
            ENDCG
        }
        Pass
        {
            Tags { "LightMode" = "ForwardAdd" }
            Blend One One
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fwdadd
            #include "UnityCG.cginc"
            #include "AutoLight.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD0;
                float3 normal : NORMAL;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
                float3 normal_world : TEXCOORD1;
                float3 pos_world : TEXCOORD2;
                LIGHTING_COORDS(3, 4)
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float4 _LightColor0;
            float _Distort;
            float _Power;
            float _Scale;
            sampler2D _ThicknessMap;
            samplerCUBE _CubeMap;
            float4 _CubeMap_HDR;
            float _EnvRotate;
            float4 _DiffuseColor;
            float4 _AddColor;
            float _Opacity;
            float4 _BaseLightColor;

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.texcoord;
                o.normal_world = normalize(mul(float4(v.normal, 0), unity_WorldToObject).xyz);
                o.pos_world = mul(unity_ObjectToWorld, v.vertex).xyz;
                TRANSFER_VERTEX_TO_FRAGMENT(o);
                return o;
            }

            half4 frag(v2f i) : SV_Target
            {
                float3 normal_dir = normalize(i.normal_world);
                float3 view_dir = normalize(_WorldSpaceCameraPos.xyz - i.pos_world);
                //_WorldSpaceLightPos0实际为平行光方向的反向
                float3 light_dir = normalize(_WorldSpaceLightPos0.xyz);
                float3 light_dir_other = normalize(_WorldSpaceLightPos0.xyz - i.pos_world);
                light_dir = lerp(light_dir, light_dir_other, _WorldSpaceLightPos0.w);

                float atten = LIGHT_ATTENUATION(i);
                //透射光
                float3 back_dir = -normalize(light_dir + normal_dir * _Distort);
                float VdotB = max(0, dot(view_dir, back_dir));
                float backlight_term = max(0, pow(VdotB, _Power)) * _Scale;
                float thickness = 1 - tex2D(_ThicknessMap, i.uv).r;
                //float NdotL = max(0, dot(normal_dir, light_dir));
                float3 backlight = backlight_term * _LightColor0.xyz * thickness * _BaseLightColor.xyz * atten;

                float3 final_color = backlight ;
                return float4(final_color, 1);
            }
            ENDCG
        }
    }
}