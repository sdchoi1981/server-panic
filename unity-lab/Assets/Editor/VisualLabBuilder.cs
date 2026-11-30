using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEditor.Build.Reporting;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;
using UnityEngine.SceneManagement;

public static class VisualLabBuilder
{
    const string Art="Assets/Generated/";
    const string Out="Assets/SceneOutput/";
    static Color C(string hex){ColorUtility.TryParseHtmlString("#"+hex,out var c);return c;}
    static void SetBool(SerializedObject o,string key,bool value){var p=o.FindProperty(key);if(p!=null)p.boolValue=value;}
    static void SetInt(SerializedObject o,string key,int value){var p=o.FindProperty(key);if(p!=null)p.intValue=value;}
    static void SetFloat(SerializedObject o,string key,float value){var p=o.FindProperty(key);if(p!=null)p.floatValue=value;}
    static void Pipeline(){
        var renderer=ScriptableObject.CreateInstance<UniversalRendererData>();
        AssetDatabase.CreateAsset(renderer,Out+"Renderer.asset");
        var pipeline=ScriptableObject.CreateInstance<UniversalRenderPipelineAsset>();
        AssetDatabase.CreateAsset(pipeline,Out+"Pipeline.asset");
        var so=new SerializedObject(pipeline);
        var list=so.FindProperty("m_RendererDataList");
        if(list==null)throw new Exception("URP renderer list not found");
        list.arraySize=1;list.GetArrayElementAtIndex(0).objectReferenceValue=renderer;
        SetInt(so,"m_DefaultRendererIndex",0);
        SetBool(so,"m_SupportsHDR",true);
        SetInt(so,"m_MSAA",4);
        SetBool(so,"m_MainLightShadowsSupported",true);
        SetInt(so,"m_MainLightShadowmapResolution",2048);
        SetFloat(so,"m_ShadowDistance",40);
        SetInt(so,"m_ShadowCascadeCount",4);
        SetBool(so,"m_SoftShadowsSupported",true);
        SetBool(so,"m_AdditionalLightShadowsSupported",true);
        so.ApplyModifiedPropertiesWithoutUndo();
        GraphicsSettings.defaultRenderPipeline=pipeline;
        QualitySettings.renderPipeline=pipeline;
        PlayerSettings.colorSpace=ColorSpace.Linear;
        AssetDatabase.SaveAssets();
    }
    static GameObject ImportModel(string name){
        string path=Art+name+".fbx";
        var importer=AssetImporter.GetAtPath(path) as ModelImporter;
        if(importer==null)throw new Exception("Missing FBX "+path);
        importer.preserveHierarchy=true;importer.importCameras=false;importer.importLights=false;importer.importAnimation=false;
        importer.SaveAndReimport();
        var asset=AssetDatabase.LoadAssetAtPath<GameObject>(path);
        if(asset==null)throw new Exception("Cannot import "+path);
        var instance=(GameObject)PrefabUtility.InstantiatePrefab(asset);
        PrefabUtility.UnpackPrefabInstance(instance,PrefabUnpackMode.Completely,InteractionMode.AutomatedAction);
        return instance;
    }
    static readonly (string key,string color,float smooth,float emission)[] Palette={
        ("cream","fff0dd",.55f,0),("ivory","fff9eb",.56f,0),("blue","128edb",.72f,0),
        ("navy","213b60",.69f,0),("rack","344d76",.72f,0),("dark","172a44",.55f,0),
        ("cyan","49e8ff",.72f,2.2f),("amber","ffc04b",.65f,1f),("glass","72c8e4",.8f,0),
        ("warm","ffdf9a",.68f,.55f),("wood","deb18a",.48f,0),("floor","f3e8d8",.5f,0),
        ("tile","c8dbe4",.52f,0),("road","647891",.35f,0),("grass","9bc456",.2f,0),
        ("leaf1","639b32",.4f,0),("leaf2","8ec447",.43f,0),("leaf3","bddc5c",.43f,0),("bark","98623f",.36f,0),
        ("pink1","ef88ad",.5f,0),("pink2","ffc3d9",.5f,0),("pink3","ffdce8",.5f,0),
        ("orange","f7a43b",.66f,0),("skin","f3b58b",.55f,0),("hair","6d3c2c",.5f,0),
        ("white","ffffff",.55f,0),("black","272238",.6f,0),("water","26bbef",.82f,.2f),
        ("green","43ba68",.6f,0),("steel","92adc7",.65f,0)
    };
    static void Materials(GameObject root){
        var shader=Shader.Find("Universal Render Pipeline/Lit");
        if(shader==null)throw new Exception("URP Lit not available");
        foreach(var renderer in root.GetComponentsInChildren<Renderer>()){
            var mats=renderer.sharedMaterials;
            for(int i=0;i<mats.Length;i++){
                string name=mats[i]!=null?mats[i].name:"cream";
                var entry=Palette.FirstOrDefault(p=>name.Equals(p.key,StringComparison.OrdinalIgnoreCase)||name.StartsWith(p.key+".",StringComparison.OrdinalIgnoreCase));
                if(entry.key==null)entry=Palette[0];
                string path=Out+"Mat_"+entry.key+".mat";
                var m=AssetDatabase.LoadAssetAtPath<Material>(path);
                if(m==null){
                    m=new Material(shader);m.SetColor("_BaseColor",C(entry.color));m.SetFloat("_Smoothness",entry.smooth);
                    if(entry.emission>0){m.EnableKeyword("_EMISSION");m.SetColor("_EmissionColor",C(entry.color)*entry.emission);}
                    AssetDatabase.CreateAsset(m,path);
                }
                mats[i]=m;
            }
            renderer.sharedMaterials=mats;
        }
    }
    static Light Direction(string name,Vector3 rotation,Color color,float intensity,bool shadow){
        var l=new GameObject(name).AddComponent<Light>();l.type=LightType.Directional;l.color=color;l.intensity=intensity;
        l.transform.rotation=Quaternion.Euler(rotation);l.shadows=shadow?LightShadows.Soft:LightShadows.None;l.shadowBias=.04f;l.shadowNormalBias=.3f;return l;
    }
    [MenuItem("Visual Lab/Generate comparison scene")]
    public static void Generate(){
        AssetDatabase.Refresh();
        if(AssetDatabase.IsValidFolder("Assets/SceneOutput"))AssetDatabase.DeleteAsset("Assets/SceneOutput");
        AssetDatabase.CreateFolder("Assets","SceneOutput");
        Pipeline();
        EditorSceneManager.NewScene(NewSceneSetup.EmptyScene,NewSceneMode.Single);
        var campus=ImportModel("Campus");Materials(campus);
        var rack=ImportModel("Rack");Materials(rack);
        var worker=ImportModel("Worker");Materials(worker);
        var slotTransforms=campus.GetComponentsInChildren<Transform>().Where(t=>t.name.StartsWith("Slot_")).OrderBy(t=>t.name).ToArray();
        if(slotTransforms.Length!=16)throw new Exception("Slot import failed: "+slotTransforms.Length);
        var staffTransforms=campus.GetComponentsInChildren<Transform>().Where(t=>t.name.StartsWith("Staff_")).ToArray();
        var target=campus.GetComponentsInChildren<Transform>().Single(t=>t.name=="CameraTarget").position;
        var viewpoint=campus.GetComponentsInChildren<Transform>().Single(t=>t.name=="CameraPosition").position;
        var cam=new GameObject("Comparison Camera").AddComponent<Camera>();cam.tag="MainCamera";
        cam.transform.position=viewpoint;cam.transform.LookAt(target);cam.orthographic=true;cam.orthographicSize=5.35f;
        cam.clearFlags=CameraClearFlags.SolidColor;cam.backgroundColor=C("badbaf");cam.allowHDR=true;cam.allowMSAA=true;
        cam.gameObject.AddComponent<UniversalAdditionalCameraData>().renderPostProcessing=true;
        RenderSettings.ambientMode=AmbientMode.Trilight;
        RenderSettings.ambientSkyColor=C("c2dfff");RenderSettings.ambientEquatorColor=C("fff0df");RenderSettings.ambientGroundColor=C("b7c790");
        Direction("Sunlight",new Vector3(48,-32,0),C("ffdeb5"),1.45f,true);
        Direction("Soft sky fill",new Vector3(34,145,0),C("c5e7ff"),.65f,false);
        var volume=new GameObject("Color and bloom").AddComponent<Volume>();volume.isGlobal=true;
        var profile=ScriptableObject.CreateInstance<VolumeProfile>();AssetDatabase.CreateAsset(profile,Out+"Volume.asset");volume.sharedProfile=profile;
        var bloom=profile.Add<Bloom>(true);bloom.intensity.Override(.22f);bloom.threshold.Override(1.15f);
        var tone=profile.Add<Tonemapping>(true);tone.mode.Override(TonemappingMode.ACES);
        var grade=profile.Add<ColorAdjustments>(true);grade.saturation.Override(8f);grade.contrast.Override(5f);
        var runtime=new GameObject("Live placement and HUD").AddComponent<UnityVisualLab>();
        runtime.cameraView=cam;runtime.target=target;
        runtime.slots=slotTransforms.Select(t=>t.position).ToArray();
        runtime.rackPrefab=PrefabUtility.SaveAsPrefabAsset(rack,Out+"Rack.prefab");
        runtime.workerPrefab=PrefabUtility.SaveAsPrefabAsset(worker,Out+"Worker.prefab");
        runtime.rackIcon=AssetDatabase.LoadAssetAtPath<Texture2D>(Art+"RackIcon.png");
        runtime.workerIcon=AssetDatabase.LoadAssetAtPath<Texture2D>(Art+"WorkerIcon.png");
        UnityEngine.Object.DestroyImmediate(rack);UnityEngine.Object.DestroyImmediate(worker);
        foreach(var t in staffTransforms)UnityEngine.Object.Instantiate(runtime.workerPrefab,t.position,Quaternion.identity);
        EditorSceneManager.SaveScene(SceneManager.GetActiveScene(),Out+"Comparison.unity");
        EditorBuildSettings.scenes=new[]{new EditorBuildSettingsScene(Out+"Comparison.unity",true)};
        AssetDatabase.SaveAssets();
    }
    public static void Build(){
        Generate();
        string path="build/UnityLab/UnityLab.x86_64";
        string[] args=Environment.GetCommandLineArgs();
        for(int i=0;i+1<args.Length;i++)if(args[i]=="-customBuildPath")path=args[i+1];
        Directory.CreateDirectory(Path.GetDirectoryName(Path.GetFullPath(path)));
        var report=BuildPipeline.BuildPlayer(new[]{Out+"Comparison.unity"},path,BuildTarget.StandaloneLinux64,BuildOptions.None);
        if(report.summary.result!=BuildResult.Succeeded)throw new Exception("Unity build failed: "+report.summary.result);
    }
}
