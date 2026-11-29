extends RefCounted
# Short practical explanations; actual costs and power come from Simulation.
const LANGS=["en","ko","ja","zh_CN"]
const HELP={
 "server":["Serve more customers.","더 많은 고객을 받을 수 있어요.","より多くのお客様に対応できます。","可以服务更多客户。"],
 "database":["Store customer data and support more requests.","고객 데이터를 저장하고 더 많은 요청을 처리해요.","顧客データを保存し、より多くの要求を処理します。","保存客户数据并处理更多请求。"],
 "cache":["Speed up repeated data requests.","자주 쓰는 데이터를 빠르게 처리해요.","よく使うデータを素早く処理します。","加快常用数据的访问。"],
 "network":["Connect your servers to customers.","서버를 외부 고객과 연결해요.","サーバーを外部のお客様につなぎます。","将服务器连接到外部客户。"],
 "router":["Connect different parts of your network.","서로 다른 네트워크를 연결해요.","異なるネットワークをつなぎます。","连接不同的网络。"],
 "switch":["Connect several devices together.","여러 장비를 서로 연결해요.","複数の機器をつなぎます。","将多台设备连接起来。"],
 "balancer":["Share traffic across your network.","네트워크 연결을 분산해요.","ネットワークの接続を分散します。","分散网络连接。"],
 "firewall":["Help protect services from attacks.","외부 공격으로부터 서비스를 보호해요.","サービスを攻撃から守ります。","帮助保护服务免受攻击。"],
 "ddos":["Help handle floods of unwanted traffic.","폭주하는 공격 트래픽을 막아줘요.","大量の攻撃トラフィックを抑えます。","帮助抵御大量恶意流量。"],
 "backup":["Help recover after data incidents.","데이터 사고 후 복구를 도와줘요.","データ障害後の復旧を助けます。","帮助在数据事故后恢复。"],
 "security":["Help respond to security incidents.","보안 사고에 대응하는 데 도움을 줘요.","セキュリティ事故への対応を助けます。","帮助应对安全事故。"],
 "ups":["Supply backup power during an outage.","정전 때 비상 전력을 공급해요.","停電時に予備電力を供給します。","停电时提供备用电力。"],
 "generator":["Provide extra electricity.","부족한 전력을 추가로 공급해요.","追加の電力を供給します。","提供额外电力。"],
 "cooler":["Keep servers from overheating.","서버가 너무 뜨거워지는 것을 막아요.","サーバーの過熱を防ぎます。","防止服务器过热。"],
 "ids":["Help detect suspicious activity.","의심스러운 활동을 발견해요.","不審な活動の検知を助けます。","帮助发现可疑活动。"],
 "ips":["Help block malicious activity.","악성 활동을 차단하는 데 도움을 줘요.","悪意のある活動を防ぎます。","帮助阻止恶意活动。"],
 "siem":["Help monitor and respond to threats.","위협을 감시하고 대응하는 데 도움을 줘요.","脅威の監視と対応を助けます。","帮助监控并应对威胁。"],
 "gpu":["Support demanding AI services.","AI 고객의 고성능 작업을 지원해요.","AIの高性能サービスを支えます。","支持高性能 AI 服务。"],
 "liquid":["Provide stronger cooling for hot equipment.","발열이 큰 장비를 강하게 냉각해요.","高発熱機器を強力に冷却します。","为高热量设备提供更强的冷却。"],
 "storage":["Provide space for customer files.","고객 파일을 저장할 공간을 제공해요.","顧客ファイルの保存場所を提供します。","提供客户文件的存储空间。"]
}
static func description(key: String, locale: String) -> String:
 var index: int=maxi(0,LANGS.find(locale))
 var choices: Array=HELP.get(key,[])
 return str(choices[index]) if not choices.is_empty() else ""
