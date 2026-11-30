using System;
using System.Collections;
using System.IO;
using UnityEngine;

public class UnityVisualLab : MonoBehaviour
{
    public Camera cameraView;
    public Vector3 target;
    public Vector3[] slots;
    public GameObject rackPrefab,workerPrefab;
    public Texture2D rackIcon,workerIcon;
    GameObject[] racks;
    int cash=97500,day=2;
    string status="Click a server tile to place or remove a rack. Q/E rotate camera.";
    bool capture;
    Texture2D frame,chip,orange,cream;
    GUIStyle normal,title,small,button;
    int count;
    Texture2D Card(Color top,Color bottom){
        int n=64;var t=new Texture2D(n,n,TextureFormat.RGBA32,false);
        for(int y=0;y<n;y++)for(int x=0;x<n;x++){
            float dx=Mathf.Max(0,Mathf.Abs(x-31.5f)-23),dy=Mathf.Max(0,Mathf.Abs(y-31.5f)-23);
            float dist=Mathf.Sqrt(dx*dx+dy*dy);Color c=Color.Lerp(bottom,top,y/63f);
            if(dist>8)c.a=0;else if(dist>6.4f||x<2||x>61||y<2||y>61)c=Color.Lerp(c,Color.black,.22f);
            t.SetPixel(x,y,c);
        }t.Apply();return t;
    }
    void Start(){
        racks=new GameObject[slots.Length];
        for(int i=0;i<slots.Length;i++)if(i%4!=3&&i!=5&&i!=9)Place(i);
        frame=Card(new Color(.18f,.78f,.99f),new Color(.02f,.43f,.75f));
        chip=Card(Color.white,new Color(.83f,.93f,1));
        orange=Card(new Color(1,.76f,.25f),new Color(.96f,.44f,.04f));
        cream=Card(new Color(1,.99f,.94f),new Color(1,.89f,.71f));
        capture=Array.Exists(Environment.GetCommandLineArgs(),a=>a=="--capture");
        if(capture)StartCoroutine(Capture());
    }
    void Place(int i){if(racks[i]!=null)return;racks[i]=Instantiate(rackPrefab,slots[i],Quaternion.identity);count++;}
    void Toggle(int i){if(racks[i]!=null){Destroy(racks[i]);racks[i]=null;count--;cash+=750;}else{Place(i);cash-=1500;}}
    void Update(){
        if(capture)return;
        if(Input.GetKey(KeyCode.Q))cameraView.transform.RotateAround(target,Vector3.up,36*Time.deltaTime);
        if(Input.GetKey(KeyCode.E))cameraView.transform.RotateAround(target,Vector3.up,-36*Time.deltaTime);
        cameraView.orthographicSize=Mathf.Clamp(cameraView.orthographicSize-Input.mouseScrollDelta.y*.25f,3.5f,8);
        if(Input.GetMouseButtonDown(0)){
            Vector2 p=Input.mousePosition;
            if(p.y<145*Screen.height/900f||p.y>815*Screen.height/900f||p.x>1240*Screen.width/1600f)return;
            int best=-1;float distance=55*Screen.height/900f;
            for(int i=0;i<slots.Length;i++){
                var projected=cameraView.WorldToScreenPoint(slots[i]);float d=Vector2.Distance(p,new Vector2(projected.x,projected.y));
                if(d<distance){distance=d;best=i;}
            }if(best>=0)Toggle(best);
        }
    }
    GUIStyle Text(int size,Color color,TextAnchor anchor=TextAnchor.MiddleLeft){
        return new GUIStyle(GUI.skin.label){fontSize=size,fontStyle=FontStyle.Bold,normal={textColor=color},alignment=anchor,wordWrap=true};
    }
    void Panel(Rect r,Texture2D t){GUI.DrawTexture(r,t,ScaleMode.StretchToFill);}
    void Txt(Rect r,string s,GUIStyle style){GUI.Label(r,s,style);}
    void Chip(float x,float w,string k,string v){
        Panel(new Rect(x,14,w,63),chip);
        Txt(new Rect(x+11,17,w-20,22),k,small);
        Txt(new Rect(x+11,35,w-20,38),v,normal);
    }
    bool Action(Rect r,string label,bool accent=false){
        Panel(r,accent?orange:cream);return GUI.Button(r,label,button);
    }
    void OnGUI(){
        if(frame==null)return;
        var navy=new Color(.06f,.17f,.37f);normal=Text(24,navy);small=Text(14,navy);title=Text(28,navy);
        button=new GUIStyle(Text(21,navy,TextAnchor.MiddleCenter));button.hover.textColor=Color.white;
        Matrix4x4 old=GUI.matrix;GUI.matrix=Matrix4x4.TRS(Vector3.zero,Quaternion.identity,new Vector3(Screen.width/1600f,Screen.height/900f,1));
        Panel(new Rect(8,5,1584,81),frame);
        Txt(new Rect(19,8,198,35),"DATA CENTER",Text(22,Color.white,TextAnchor.MiddleCenter));
        Txt(new Rect(19,34,198,41),"TYCOON",Text(32,new Color(1,.82f,.18f),TextAnchor.MiddleCenter));
        Chip(225,140,"COMPANY","Lv.1");Chip(370,185,"CASH",cash.ToString("C0",System.Globalization.CultureInfo.GetCultureInfo("en-US")));
        Chip(560,185,"DAILY PROFIT","+$1,215/day");Chip(750,150,"REPUTATION","56 / 100");Chip(905,100,"DAY",day.ToString("000"));
        if(Action(new Rect(1011,14,148,63),"Next day",true)){day++;cash+=1215;}
        string[] names={"1×","Save","Roof","Infra","Focus"};
        for(int i=0;i<names.Length;i++)if(Action(new Rect(1165+i*84,14,79,63),names[i]))status=names[i]+" — prototype UI only";
        Panel(new Rect(1240,98,350,635),frame);Panel(new Rect(1250,110,330,612),chip);
        Txt(new Rect(1260,118,310,36),"YOUR COMPANY JOURNEY",Text(18,navy,TextAnchor.MiddleCenter));
        Txt(new Rect(1262,156,306,45),"Grow your business",title);
        for(int i=0;i<3;i++){
            Txt(new Rect(1264,216+i*42,105,32),new[]{"Capacity","Power","Cooling"}[i],small);
            Panel(new Rect(1370,225+i*42,145,16),cream);Panel(new Rect(1370,225+i*42,145*new[]{.74f,.68f,.82f}[i],16),frame);
            Txt(new Rect(1520,216+i*42,55,32),new[]{"74%","68%","82%"}[i],small);
        }
        Panel(new Rect(1257,360,316,350),cream);Panel(new Rect(1263,366,304,39),orange);
        Txt(new Rect(1263,369,304,32),"NEXT OPPORTUNITY",Text(20,Color.white,TextAnchor.MiddleCenter));
        if(rackIcon!=null)for(int i=0;i<3;i++)GUI.DrawTexture(new Rect(1272+i*87,418+(i==1?0:20),120,120),rackIcon,ScaleMode.ScaleToFit);
        Txt(new Rect(1268,546,292,48),"Expand Rack Capacity",Text(23,navy,TextAnchor.MiddleCenter));
        Txt(new Rect(1268,593,292,40),"+$1,215 / day",Text(24,new Color(.05f,.55f,.20f),TextAnchor.MiddleCenter));
        if(Action(new Rect(1269,651,292,45),"Company growth",true))status="Select a server tile";
        Panel(new Rect(231,750,1120,142),frame);
        string[] dock={"Equipment","Rooms","Staff","Clients","Upgrade","Expand"};
        for(int i=0;i<6;i++){
            var r=new Rect(241+i*183,760,175,122);
            if(Action(r,""))status=dock[i]+" — prototype UI only";
            var icon=i==0||i==5?rackIcon:i==2?workerIcon:null;
            if(icon!=null)GUI.DrawTexture(new Rect(r.x+40,r.y+1,95,90),icon,ScaleMode.ScaleToFit);
            else Txt(new Rect(r.x,r.y+7,r.width,75),new[]{"","ROOM","","BIZ","UP",""}[i],Text(34,navy,TextAnchor.MiddleCenter));
            Txt(new Rect(r.x,r.y+89,r.width,28),dock[i],Text(20,navy,TextAnchor.MiddleCenter));
        }
        Panel(new Rect(680,140,215,48),cream);Txt(new Rect(685,144,205,40),$"RACKS {count} / {slots.Length}",Text(22,navy,TextAnchor.MiddleCenter));
        Txt(new Rect(15,704,1010,40),status,small);
        GUI.matrix=old;
    }
    IEnumerator Capture(){
        Screen.SetResolution(1600,900,false);
        for(int i=0;i<12;i++)yield return new WaitForEndOfFrame();
        Directory.CreateDirectory("unity-captures");
        ScreenCapture.CaptureScreenshot("unity-captures/actual-unity.png");
        yield return new WaitForSeconds(1.5f);
        int old=count;Toggle(5);
        if(count==old){Application.Quit(1);yield break;}
        for(int i=0;i<6;i++)yield return new WaitForEndOfFrame();
        ScreenCapture.CaptureScreenshot("unity-captures/actual-placement.png");
        yield return new WaitForSeconds(1.5f);
        Application.Quit(File.Exists("unity-captures/actual-unity.png")&&File.Exists("unity-captures/actual-placement.png")?0:1);
    }
}
