using UnityEngine;

[ExecuteInEditMode]
public class Zoom : MonoBehaviour
{
    public Vector4 vec2MousePos;
    [Range(0.1f, 1f)]
    [SerializeField] private float fZoomFactor = 1f;
    public Material material;

    void Awake()
    {
        vec2MousePos = new Vector4(0, 0, 0, 0);
    }

    // Update is called once per frame
    void Update()
    {
        if (Input.GetMouseButton(0))
        {
            // 获取鼠标当前位置  
            Vector2 mousePos = Input.mousePosition;
            vec2MousePos.x = mousePos.x / Screen.width;
            vec2MousePos.y = mousePos.y / Screen.height;
            Debug.Log(vec2MousePos);
        }
    }
    private void OnRenderImage(RenderTexture source, RenderTexture destination)
    {
        if (material)
        {
            material.SetVector("_MousePos", vec2MousePos);
            material.SetFloat("_ZoomFactor", fZoomFactor);
            Graphics.Blit(source, destination);
        }
        else
        {
            Graphics.Blit(source, destination);
        }
    }
}
