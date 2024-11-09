Shader "Unlit/Snow" {
    Properties // 定义Shader的属性
    {
        _MainTex ("Base (RGB)", 2D) = "white" { }// 基础纹理
        _SnowTex ("Snow (RGB)", 2D) = "white" { }// 雪纹理
        _SnowAmount ("Snow Amount", Range(0, 1)) = 0.5 // 积雪覆盖量

    }
    SubShader {
        Tags { "RenderType" = "Opaque" }// 设置渲染类型为不透明
        LOD 100
        Pass {
            CGPROGRAM
            #pragma vertex vert // 指定顶点着色器函数
            #pragma fragment frag // 指定片元着色器函数
            #include "UnityCG.cginc"
            struct appdata {
                float4 vertex : POSITION; // 顶点位置
                float2 uv : TEXCOORD0; // 纹理坐标

            };
            struct v2f {
                float2 uv : TEXCOORD0; // 传递给片元着色器的纹理坐标
                float4 vertex : SV_POSITION; // 裁剪空间中的顶点位置

            };
            sampler2D _MainTex;
            sampler2D _SnowTex;
            float _SnowAmount;

            v2f vert(appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex); // 将顶点从对象空间转换到裁剪空间
                o.uv = v.uv; // 传递纹理坐标到片元着色器
                return o;
            }
            fixed4 frag(v2f i) : SV_Target
            {
                fixed4 colBase = tex2D(_MainTex, i.uv); // 从基础纹理中采样颜色
                fixed4 colSnow = tex2D(_SnowTex, i.uv); // 从雪纹理中采样颜色
                // 根据积雪覆盖量混合基础颜色和雪颜色
                fixed4 finalCol = lerp(colBase, colSnow, _SnowAmount);
                return finalCol;

            }
            ENDCG
        }
    }
    FallBack "Diffuse"

}