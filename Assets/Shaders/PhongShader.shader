Shader "Unlit/PhongShader"
{
    Properties
    {
        [Header(Textures)]
        _BaseMap ("Base Map", 2D) = "white" {}
        _BaseColor ("Base Color", Color) = (1,1,1,1)
    }
    SubShader
    {
        Tags 
        { 
            "RenderPipeline"="UniversalRenderPipeline" 
            "RenderType"="Opaque"
        }

        HLSLINCLUDE
            #pragma multi_compile _MAIN_LIGHT_SHADOWS // 主光源阴影
            #pragma multi_compile _MAIN_LIGHT_SHADOWS_CASCADE // 主光源阴影级联
            #pragma multi_compile _MAIN_LIGHT_SHADOWS_SCREEN // 主光源阴影屏幕空间

            #pragma multi_compile_fragment _LIGHT_LAYERS // 光照层
            #pragma multi_compile_fragment _LIGHT_COOKIES // 光照饼干
            #pragma multi_compile_fragment _SCREEN_SPACE_OCCLUSION // 屏幕空间遮挡
            #pragma multi_compile_fragment _ADDITIONAL_LIGHT_SHADOWS // 额外光源阴影
            #pragma multi_compile_fragment _SHADOWS_SOFT // 阴影软化

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl" // 核心库
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl" // 光照库

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseColor;
                sampler2D _BaseMap;
            CBUFFER_END
        ENDHLSL

        Pass
        {
            Name "UniversalForward"
            Tags { "LightMode" = "UniversalForward" }

            HLSLPROGRAM 
                #pragma vertex MainVS
                #pragma fragment MainPS

                struct Attributes
                {
                    float4 positionOS : POSITION;
                    float3 normalOS : NORMAL0;
                };

                struct Varyings
                {
                    float4 positionCS : SV_POSITION;
                    float3 positionWS : TEXCOORD0;
                    float3 normalWS : TEXCOORD1;
                };

                void MainVS(
                    in Attributes attributes,
                    out Varyings varyings)
                {
                    VertexPositionInputs vertexPositionInputs = GetVertexPositionInputs(attributes.positionOS.xyz);
                    varyings.positionCS = vertexPositionInputs.positionCS;
                    varyings.positionWS = vertexPositionInputs.positionWS;

                    VertexNormalInputs vertexNormalInputs = GetVertexNormalInputs(attributes.normalOS);
                    varyings.normalWS = vertexNormalInputs.normalWS;

                }   
                
                void MainPS(in Varyings varyings, out float4 fragColor : SV_Target0)
                {
                    Light light = GetMainLight();
                    float3 V = normalize(GetWorldSpaceViewDir(varyings.positionWS));
                    float3 N = normalize(varyings.normalWS);
                    float3 L = normalize(light.direction);
                    float3 H = normalize(V+L);

                    float NdotL = saturate(dot(N, L));
                    float NdotH = saturate(dot(N, H));

                    float3 diffuse = 0.8 * _BaseColor.rgb * NdotL;
                    float3 ambient = 0.2 * _BaseColor.rgb;
                    float specular = pow(NdotH, 32);


                    float3 finalColor = diffuse + ambient + specular;
                    fragColor = float4(finalColor, 1.0);
                }

            ENDHLSL
        }

    }
}
