Shader "Course/Pixelation"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" { }
        _PixelSize ("Pixel Size", Range(1, 256)) = 64
    }
    SubShader
    {
        Tags { "Queue" = "Transparent" }
        Blend SrcAlpha OneMinusSrcAlpha

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "UnityCG.cginc"

            struct appdata
            {
                float4 vertex : POSITION;
                float2 texcoord : TEXCOORD0;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 pos : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float _PixelSize;

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.texcoord, _MainTex);
                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                fixed4 col;

                //整张图变成_Pixel个像素的图片，强制转换int型确认在哪个像素内，精度变低
                float ratioX = (int) (i.uv.x * _PixelSize) / _PixelSize;
                float ratioY = (int) (i.uv.y * _PixelSize) / _PixelSize;
                float2 pixelUV = float2(ratioX, ratioY);
                col = tex2D(_MainTex, pixelUV);
                if (col.a < 0.5)
                {
                    col.a = 0;
                }

                return col;
            }
            ENDCG
        }
    }
}