Shader "Course/Ground_glass"
{
    Properties
    {
        _Color ("Main Color", Color) = (1, 1, 1, 1)
        _BumpAmt ("Distortion", Range(0, 128)) = 10
        _MainTex ("Tint Color (RGB)", 2D) = "white" { }
        _BumpMap ("Normalmap", 2D) = "bump" { }
        _Size ("Size", Range(0, 20)) = 1
    }

    Category
    {
        Tags { "RenderType" = "Opaque" "Queue" = "Transparent" "IgnoreProjector" = "True" }

        SubShader
        {
            //横向模糊
            GrabPass
            {
                //为屏幕内容创建一张纹理
                Tags { "LightMode" = "Always" }
            }
            Pass
            {
                Tags { "LightMode" = "Always" }

                CGPROGRAM
                #pragma vertex vert
                #pragma fragment frag
                #pragma fragmentoption ARB_precision_hint_fastest
                #include "UnityCG.cginc"

                struct appdata_t
                {
                    float4 vertex : POSITION;
                    float2 texcoord : TEXCOORD0;
                };

                struct v2f
                {
                    float4 pos : POSITION;
                    float4 uvgrab : TEXCOORD0;
                };

                v2f vert(appdata_t v)
                {
                    v2f o;
                    o.pos = UnityObjectToClipPos(v.vertex);
                    //#if UNITY_UV_STARTS_AT_TOP
                    //    float scale = -1.0;
                    //#else
                    //    float scale = 1.0;
                    //#endif
                    //o.uvgrab.xy = (float2(o.vertex.x, o.vertex.y * scale) + o.vertex.w) * 0.5;
                    //o.uvgrab.zw = o.vertex.zw;
                    //平透式纹理坐标映射，计算纹理坐标
                    o.uvgrab = ComputeGrabScreenPos(o.pos);
                    return o;
                }
                
                //引用GrabPass纹理
                sampler2D _GrabTexture;
                //纹理分辨率
                float4 _GrabTexture_TexelSize;
                float _Size;

                fixed4 frag(v2f i) : COLOR
                {
                    //tex2Dproj 将坐标从正交投影转换到透视投影（裁剪空间坐标分量w归一）
                    //fixed4 col = tex2Dproj(_GrabTexture, UNITY_PROJ_COORD(i.uvgrab));
                    //return col;

                    fixed4 sum = fixed4(0, 0, 0, 0);
                    #define GRABPIXEL(weight, kernelx) tex2Dproj(_GrabTexture, UNITY_PROJ_COORD(float4(i.uvgrab.x + _GrabTexture_TexelSize.x * kernelx * _Size, i.uvgrab.y, i.uvgrab.z, i.uvgrab.w))) * weight
                    sum += GRABPIXEL(0.05, -4.0);
                    sum += GRABPIXEL(0.09, -3.0);
                    sum += GRABPIXEL(0.12, -2.0);
                    sum += GRABPIXEL(0.15, -1.0);
                    sum += GRABPIXEL(0.18, 0.0);
                    sum += GRABPIXEL(0.15, +1.0);
                    sum += GRABPIXEL(0.12, +2.0);
                    sum += GRABPIXEL(0.09, +3.0);
                    sum += GRABPIXEL(0.05, +4.0);

                    return sum;
                }
                ENDCG
            }

            //纵向模糊
            GrabPass
            {
                //不具有命名标识的纹理，每次使用前都需要通过GrabPass命令创建纹理
                Tags { "LightMode" = "Always" }
            }
            Pass
            {
                Tags { "LightMode" = "Always" }

                CGPROGRAM
                #pragma vertex vert
                #pragma fragment frag
                #pragma fragmentoption ARB_precision_hint_fastest
                #include "UnityCG.cginc"

                struct appdata_t
                {
                    float4 vertex : POSITION;
                    float2 texcoord : TEXCOORD0;
                };

                struct v2f
                {
                    float4 pos : POSITION;
                    float4 uvgrab : TEXCOORD0;
                };

                v2f vert(appdata_t v)
                {
                    v2f o;
                    o.pos = UnityObjectToClipPos(v.vertex);
                    o.uvgrab = ComputeGrabScreenPos(o.pos);
                    return o;
                }

                sampler2D _GrabTexture;
                float4 _GrabTexture_TexelSize;
                float _Size;

                fixed4 frag(v2f i) : COLOR
                {
                    //fixed4 col = tex2Dproj(_GrabTexture, UNITY_PROJ_COORD(i.uvgrab));
                    //return col;

                    fixed4 sum = fixed4(0, 0, 0, 0);
                    #define GRABPIXEL(weight, kernely) tex2Dproj(_GrabTexture, UNITY_PROJ_COORD(float4(i.uvgrab.x, i.uvgrab.y + _GrabTexture_TexelSize.y * kernely * _Size, i.uvgrab.z, i.uvgrab.w))) * weight

                    sum += GRABPIXEL(0.05, -4.0);
                    sum += GRABPIXEL(0.09, -3.0);
                    sum += GRABPIXEL(0.12, -2.0);
                    sum += GRABPIXEL(0.15, -1.0);
                    sum += GRABPIXEL(0.18, 0.0);
                    sum += GRABPIXEL(0.15, +1.0);
                    sum += GRABPIXEL(0.12, +2.0);
                    sum += GRABPIXEL(0.09, +3.0);
                    sum += GRABPIXEL(0.05, +4.0);

                    return sum;
                }
                ENDCG
            }

            // 法线扭曲
            GrabPass
            {
                Tags { "LightMode" = "Always" }
            }
            Pass
            {
                Tags { "LightMode" = "Always" }

                CGPROGRAM
                #pragma vertex vert
                #pragma fragment frag
                #pragma fragmentoption ARB_precision_hint_fastest
                #include "UnityCG.cginc"

                struct appdata_t
                {
                    float4 vertex : POSITION;
                    float2 texcoord : TEXCOORD0;
                };

                struct v2f
                {
                    float4 pos : POSITION;
                    float4 uvgrab : TEXCOORD0;
                    float2 uvbump : TEXCOORD1;
                    float2 uvmain : TEXCOORD2;
                };

                float _BumpAmt;
                sampler2D _BumpMap;
                float4 _BumpMap_ST;
                sampler2D _MainTex;
                float4 _MainTex_ST;
                 fixed4 _Color;
                sampler2D _GrabTexture;
                float4 _GrabTexture_TexelSize;

                v2f vert(appdata_t v)
                {
                    v2f o;
                    o.pos = UnityObjectToClipPos(v.vertex);
                    o.uvgrab = ComputeGrabScreenPos(o.pos);

                    o.uvbump = TRANSFORM_TEX(v.texcoord, _BumpMap);
                    o.uvmain = TRANSFORM_TEX(v.texcoord, _MainTex);
                    return o;
                }

                // 通过法线贴图的xy分量进行扭曲，然后将扭曲后的法线贴图和原图混合，得到扭曲后的颜色。
                fixed4 frag(v2f i) : COLOR
                {
                    //对法线纹理的采样结果进行反映射,求出normal的xy分量
                    half2 bump = UnpackNormal(tex2D(_BumpMap, i.uvbump)).rg;
                    float2 offset = bump * _BumpAmt * _GrabTexture_TexelSize.xy;
                    i.uvgrab.xy = offset * i.uvgrab.z + i.uvgrab.xy;

                    half4 col = tex2Dproj(_GrabTexture, UNITY_PROJ_COORD(i.uvgrab));
                    half4 tint = tex2D(_MainTex, i.uvmain) * _Color;

                    return col * tint;
                }
                ENDCG
            }
        }
    }
}