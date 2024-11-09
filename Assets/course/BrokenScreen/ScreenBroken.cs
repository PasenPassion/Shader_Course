using System.Collections;
using System.Collections.Generic;
using UnityEngine;

[ExecuteInEditMode]
public class ScreenBroken : MonoBehaviour
{
    public Material mat;
    [Range(0, 1)]
    public float NormalScale = 0;

    private void OnRenderImage(RenderTexture src, RenderTexture dest)
    {
        mat.SetFloat("_BrokenScale", NormalScale);
        Graphics.Blit(src, dest);

    }

}
