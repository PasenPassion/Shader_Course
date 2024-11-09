Shader "Course/Magnifier_1"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" { }
        _ZoomFactor ("Zoom Factor", Range(0.1, 1)) = 1.0
        _MousePos ("Mouse Position", Vector) = (0, 0, 0, 0)
        _CircleRadius ("Circle Radius", Range(0.1, 10)) = 1.0
        _CircleEdgeStrength ("Circle Edge Strength", Range(0, 1)) = 0.5
    }
    SubShader
    {
        Tags { "RenderType" = "Opaque" }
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
            float _ZoomFactor;
            float4 _MousePos;
            float _CircleRadius;
            float _CircleEdgeStrength;

            v2f vert(appdata v)
            {
                v2f o;
                o.pos = UnityObjectToClipPos(v.vertex);
                o.uv = v.texcoord;

                return o;
            }

            fixed4 frag(v2f i) : SV_Target
            {
                //以高度为基准，获取屏幕宽高的比例
                float2 wide_high_scale = float2(_ScreenParams.x / _ScreenParams.y, 1);
                //获取鼠标位置
                float2 center = _MousePos;
                float2 dir = center - i.uv;

                float distance = length(dir * wide_high_scale);
                //判断是否在圆上，超出返回0，实现边缘扰动效果
                float isZoomArea = smoothstep(_CircleRadius + _CircleEdgeStrength, _CircleRadius, distance);
                //float isZoomArea = 1-step(_CircleRadius, distance);

                //原理是uv取离鼠标更近的点，实现放大效果
                fixed4 col = tex2D(_MainTex, i.uv + dir * _ZoomFactor * isZoomArea);
                return col;
            }
            ENDCG
        }
    }
}