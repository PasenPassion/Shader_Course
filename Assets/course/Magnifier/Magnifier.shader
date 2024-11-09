Shader "Course/Magnifier"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" { }
        _ZoomFactor ("Zoom Factor", Range(0.1, 10)) = 1.0
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" "Queue" = "Transparent" }
        GrabPass
        {
            Tags { "LightMode" = "Always" }
        }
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
                float4 uvgrab : TEXCOORD1;
                float4 pos : SV_POSITION;
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            float _ZoomFactor;
            sampler2D _GrabTexture;

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.texcoord;
                o.uvgrab = ComputeGrabScreenPos(o.pos);

                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                float2 dir = -i.uv;

                //fixed isZoomArea = 1 - step(_CircleRadius, length(dir));
                i.uvgrab.x += _ZoomFactor / 10 * dir.x;
                i.uvgrab.y += _ZoomFactor / 10 * dir.y;
                fixed4 col = tex2Dproj(_GrabTexture, UNITY_PROJ_COORD(i.uvgrab));
                return col;
            }
            ENDCG
        }
    }
}