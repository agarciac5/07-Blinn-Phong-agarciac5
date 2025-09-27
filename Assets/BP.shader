Shader "Custom/BP"
{
    Properties
    {
        _MainTex ("Texture", 2D) = "white" {}
        _SpecularTex ("Specular Texture", 2D) = "black" {}
        _SpecularInt ("Specular Intensity", Range(0, 1)) = 1
        _SpecularPow ("Specular Power", Range(1, 128)) = 64
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" "LightMode"="ForwardBase" }
        LOD 100

        Pass
        {
            CGPROGRAM
            #pragma vertex vert
            #pragma fragment frag
            #pragma multi_compile_fog

            #include "UnityCG.cginc"

            // --- Función de Blinn-Phong ---
            float3 SpecularShading
            (
                float3 colorRefl,    // color de reflexión especular
                float specularInt,   // intensidad especular
                float3 normal,       // n
                float3 lightDir,     // l
                float3 viewDir,      // e
                float specularPow    // shininess
            )
            {
                float3 h = normalize(lightDir + viewDir); // halfway vector
                return colorRefl * specularInt * pow(max(0, dot(normal, h)), specularPow);
            }

            struct appdata
            {
                float4 vertex : POSITION;
                float2 uv : TEXCOORD0;
                float3 normal : NORMAL;
            };

            struct v2f
            {
                float2 uv : TEXCOORD0;
                float4 vertex : SV_POSITION;
                float3 normal_world : TEXCOORD1;
                float3 vertex_world : TEXCOORD2;
                UNITY_FOG_COORDS(3)
            };

            sampler2D _MainTex;
            float4 _MainTex_ST;
            sampler2D _SpecularTex;
            float _SpecularInt;
            float _SpecularPow;
            float4 _LightColor0;

            v2f vert (appdata v)
            {
                v2f o;
                o.vertex = UnityObjectToClipPos(v.vertex);
                o.uv = TRANSFORM_TEX(v.uv, _MainTex);
                UNITY_TRANSFER_FOG(o,o.vertex);
                o.normal_world = UnityObjectToWorldNormal(v.normal);
                o.vertex_world = mul(unity_ObjectToWorld, v.vertex).xyz;
                return o;
            }

            fixed4 frag (v2f i) : SV_Target
            {
                fixed4 col = tex2D(_MainTex, i.uv);

                float3 viewDir = normalize(_WorldSpaceCameraPos - i.vertex_world);

                
                float3 lightDir;
                if (_WorldSpaceLightPos0.w == 0)
                {
                    //luz direccional
                    lightDir = normalize(_WorldSpaceLightPos0.xyz);
                }
                else
                {
                    //luz puntual
                    lightDir = normalize(_WorldSpaceLightPos0.xyz - i.vertex_world);
                }

                float3 normal = normalize(i.normal_world);

                fixed3 colorRefl = _LightColor0.rgb;
                
                fixed3 specCol = max(tex2D(_SpecularTex, i.uv).rgb, 2) * colorRefl;

                
                float diff = max(0, dot(normal, lightDir));
                col.rgb *= diff * colorRefl;

                
                half3 specular = SpecularShading(specCol, _SpecularInt, normal, lightDir, viewDir, _SpecularPow);
                col.rgb += specular;

                UNITY_APPLY_FOG(i.fogCoord, col);
                return col;
            }

            ENDCG
        }
    }
}
