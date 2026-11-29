extends RefCounted
const LANGS = ["en","ko","ja","zh_CN"]
const WORDS = {
 "Choose equipment to see its benefits.": ["장비를 선택하면 구매 효과를 확인할 수 있어요.","設備を選ぶと効果がわかります。","选择设备查看其作用。"],
 "Data center operations": ["데이터센터 운영","データセンター運営","数据中心运营"],
 "Start / pause (Space)": ["시작 / 일시정지 (Space)","開始 / 一時停止 (Space)","开始 / 暂停 (Space)"],
 "Next day (N)": ["다음 날 (N)","翌日 (N)","下一天 (N)"],
 "Recommended action (G)": ["추천 행동 (G)","おすすめの操作 (G)","建议操作 (G)"],
 "Toggle equipment (B)": ["장비 상점 열기/닫기 (B)","設備ショップの開閉 (B)","打开/关闭设备商店 (B)"],
 "Startup": ["스타트업","スタートアップ","初创企业"],
 "Regional data center": ["지역 데이터센터","地域データセンター","区域数据中心"],
 "Enterprise data center": ["기업 전문 데이터센터","企業向けデータセンター","企业级数据中心"],
 "Cloud provider": ["클라우드 전문 기업","クラウド事業者","云服务商"],
 "Global data center": ["글로벌 데이터센터 기업","グローバルデータセンター","全球数据中心"],
 "Claim promotion": ["회사 승급","昇格を受け取る","领取晋级"],
 "Company level up!": ["회사 레벨업!","会社レベルアップ！","公司升级！"],
 "Your company is ready to grow!": ["회사 승급 준비 완료!","会社の昇格準備完了！","公司已准备晋级！"],
 "All company ranks achieved!": ["모든 회사 성장 단계 달성!","全ランク達成！","已达成所有公司等级！"],
 "Next rank": ["다음 단계","次のランク","下一等级"],
 "Expand to %d×%d": ["%d×%d 시설 확장","施設を %d×%d に拡張","扩建至 %d×%d"],
 "Market contracts won": ["시장 계약 수주","契約獲得","赢得市场合同"],
 "Employees": ["직원","従業員","员工"],
 "Completed contracts": ["완료 계약","完了契約","已完成合同"],
 "Successful customer events": ["고객 이벤트 성공","顧客イベント成功","成功客户活动"],
 "Connected GPU capacity": ["연결된 GPU 성능","接続済み GPU 能力","已连接 GPU 容量"],
 "Your wins %d · Rival wins %d": ["우리 회사 수주 %d · 경쟁사 합계 %d","自社受注 %d・競合合計 %d","本公司中标 %d · 竞争对手合计 %d"],
 "Customer stories": ["고객 스토리","顧客ストーリー","客户故事"],
 "A customer needs your help!": ["고객이 도움을 요청했어요!","お客様が助けを求めています！","客户需要你的帮助！"],
 "A small game studio needs extra hosting for its weekend launch.": ["작은 게임 개발사가 주말 출시를 위해 추가 서버 용량을 요청했어요.","小さなゲーム会社が週末の発売に追加容量を求めています。","一家小游戏工作室需要额外容量支持周末发布。"],
 "Shopping festival": ["쇼핑 축제","ショッピング祭","购物节"],
 "An online shop expects a rush of orders during its sale.": ["온라인 쇼핑몰의 할인 행사로 주문이 몰릴 예정이에요.","通販のセールで注文急増が見込まれます。","网店促销期间预计订单激增。"],
 "Banking service trial": ["은행 서비스 시범 운영","銀行サービスの試験運用","银行服务试运行"],
 "A finance client wants a reliable trial before expanding its service.": ["금융 고객이 서비스 확장 전 안정적인 시험 운영을 원해요.","金融顧客がサービス拡大前の安定した試験を求めています。","金融客户希望扩展前进行可靠的试运行。"],
 "AI product premiere": ["AI 제품 공개","AI製品発表","AI 产品首发"],
 "An AI company is preparing a public demonstration.": ["AI 기업이 신제품 공개 시연을 준비 중이에요.","AI企業が公開デモを準備しています。","一家 AI 公司正在准备公开演示。"],
 "Paid support": ["유료 지원 이용","有料支援を利用","使用付费支持"],
 "Host the full event": ["직접 전체 행사 운영","全イベントを自社運営","自行承载整个活动"],
 "Reward $%d · Extra load %d": ["보상 $%d · 추가 부하 %d","報酬 $%d・追加負荷 %d","奖励 $%d · 额外负载 %d"],
 "Required service health %.0f%% for two days": ["2일간 서비스 안정성 %.0f%% 필요","2日間の稼働率 %.0f%% が必要","连续两天服务稳定性 %.0f%%"],
 "Choose by day %d": ["%d일까지 선택","%d日までに選択","第 %d 天前选择"],
 "Decline request": ["요청 거절","依頼を断る","拒绝请求"],
 "Customer request declined": ["고객 요청 거절","顧客依頼を辞退","已拒绝客户请求"],
 "Customer request expired": ["고객 요청 만료","顧客依頼の期限切れ","客户请求已过期"],
 "Customer event missed its target": ["고객 이벤트 목표 미달","顧客イベント目標未達","客户活动未达标"],
 "Customer event completed!": ["고객 이벤트 성공!","顧客イベント成功！","客户活动成功！"],
 "Event reward $%d": ["이벤트 보상 $%d","イベント報酬 $%d","活动奖励 $%d"],
 "Success %d · Failed %d": ["성공 %d · 실패 %d","成功 %d・失敗 %d","成功 %d · 失败 %d"],
 "Days left %d · Reward $%d": ["남은 기간 %d일 · 보상 $%d","残り %d日・報酬 $%d","剩余 %d 天 · 奖励 $%d"],
 "Office desk": ["사무용 책상","オフィスデスク","办公桌"],
 "Control desk": ["관제 데스크","管制デスク","监控台"],
 "Lounge sofa": ["휴게실 소파","ラウンジソファ","休息室沙发"],
 "Indoor plant": ["실내 화분","観葉植物","室内绿植"],
 "Coffee station": ["커피 코너","コーヒーコーナー","咖啡角"],
 "Office cabinet": ["사무용 캐비닛","オフィスキャビネット","办公柜"],
 "Replace existing furniture in a compatible room.": ["해당 공간의 기존 가구를 교체하세요.","対応する部屋の家具を交換しよう。","在适合的房间内更换现有家具。"],
 "Furniture installed!": ["가구 설치 완료!","家具の設置完了！","家具安装完成！"],
 "Choose a compatible furnished slot and check your funds.": ["교체 가능한 가구 칸과 보유 자금을 확인하세요.","交換可能な家具マスと資金を確認。","选择可更换家具的位置并确认资金。"],
 "Expand to 7×7": ["시설 7×7 확장","施設を7×7に拡張","将设施扩建至7×7"],
 "Win 2 market contracts": ["신규 시장 계약 2건 확보","市場契約を2件獲得","赢得2份市场合同"],
 "Hire 3 employees": ["직원 3명 고용","従業員を3人雇用","雇用3名员工"],
 "Next chapter: growing company": ["다음 목표: 성장 기업","次の目標：成長企業","下一目标：成长企业"],
 "Furnish your workplace": ["사무실 꾸미기","職場を整えよう","布置工作场所"],
 "Technical details": ["기술 정보","技術詳細","技术详情"],
 "Equipment ready!": ["장비 설치 완료!","設備の準備完了！","设备已就绪！"],
 "Capacity upgraded!": ["처리 용량 증가!","処理能力アップ！","容量已提升！"],
 "Facility expanded!": ["시설 확장 완료!","施設を拡張！","设施已扩建！"],
 "Equipment upgraded!": ["장비 업그레이드 완료!","設備アップグレード完了！","设备升级成功！"],
 "Your company is open!": ["회사 창업 성공!","会社を設立しました！","公司开业！"],
 "First customer!": ["첫 고객 확보!","最初の顧客を獲得！","第一位客户！"],
 "First service day complete!": ["첫 운영 성공!","初日の運営完了！","首日运营完成！"],
 "Launch complete!": ["출시 대응 완료!","ローンチ完了！","上线完成！"],
 "Welcome to the team!": ["새 직원 합류!","チームへようこそ！","欢迎加入团队！"],
 "New customer!": ["신규 고객 확보!","新規顧客を獲得！","获得新客户！"],
 "Regional provider unlocked!": ["지역 사업자 단계 해금!","地域事業者を解放！","解锁区域服务商！"],
 "Required security and AI equipment": ["필요한 보안 및 AI 장비","必要なセキュリティ・AI設備","所需安全与 AI 设备"],
 "Required reputation": ["필요 평판","必要な評判","所需声誉"],
 "Contract length %d days": ["계약 기간 %d일","契約期間 %d 日","合同期限 %d 天"],
 "Prepare the order, then sign the contract.": ["주문을 준비하고 고객과 계약하세요.","注文を準備し、契約しましょう。","准备订单，然后签订合同。"],
 "NEXT STEP": ["다음 목표","次の目標","下一步"],
 "Win customers. Build your empire.": ["고객을 모아 최고의 기업으로 성장하세요!","顧客を増やし、企業を成長させよう！","赢得客户，打造商业帝国！"],
 "Game options": ["게임 옵션","ゲームオプション","游戏选项"],
 "Your business": ["나의 회사","あなたの会社","你的公司"],
 "Open your first office": ["첫 사무실을 마련하세요","最初のオフィスを開こう","开设第一间办公室"],
 "A customer is waiting": ["첫 고객이 기다려요","お客様が待っています","客户正在等待"],
 "Earn your first daily income": ["첫 매출을 올리세요","初めての売上を得よう","赚取第一笔收入"],
 "Keep your first customer happy": ["첫 고객을 만족시키세요","最初のお客様を満足させよう","让第一位客户满意"],
 "Win a bigger customer": ["더 큰 고객을 확보하세요","大きな顧客を獲得しよう","赢得更大的客户"],
 "Grow a profitable company": ["흑자 기업으로 성장하세요","黒字企業に成長しよう","成长为盈利公司"],
 "Choose an office": ["사무실 선택","オフィスを選ぶ","选择办公室"],
 "Prepare the order": ["주문 준비","注文を準備","准备订单"],
 "Run a day": ["하루 운영","1日運営","运营一天"],
 "Review the launch": ["출시 대응","ローンチに対応","处理上线"],
 "Hire an employee": ["직원 고용","従業員を雇う","雇用员工"],
 "Review the offer": ["계약 검토","提案を確認","查看订单"],
 "Customer order": ["고객 주문","顧客の注文","客户订单"],
 "Daily income $%d · Upfront $%d": ["일일 매출 $%d · 계약금 $%d","日額売上 $%d・契約金 $%d","每日收入 $%d · 预付款 $%d"],
 "Ready to serve the customer": ["서비스 준비 완료","サービス提供準備完了","服务准备完成"],
 "Contract signed": ["계약 성공!","契約成立！","签约成功！"],
 "Daily income $%d": ["일일 기본 매출 $%d","基本日額売上 $%d","每日基础收入 $%d"],
 "Customer event": ["고객 이벤트","顧客イベント","客户事件"],
 "Launch bonus $%d": ["출시 보너스 $%d","ローンチ報酬 $%d","上线奖励 $%d"],
 "Installation payment $%d": ["설치 계약금 $%d","設置契約金 $%d","安装预付款 $%d"],
 "Enough capacity for the order": ["주문 처리 용량 확보","注文に十分な処理能力","订单所需容量已满足"],
 "Employee hired": ["직원 고용 완료","従業員を雇用済み","已雇用员工"],
 "Profitable days %d / 3": ["연속 흑자 %d / 3일","連続黒字 %d / 3日","连续盈利 %d / 3 天"],
 "New chapter unlocked": ["새 성장 단계 해금!","新しい成長段階を解放！","解锁新成长阶段！"],
 "CUSTOMERS": ["고객 수","顧客数","客户数"],
 "SERVICE HEALTH": ["서비스 안정성","サービス稼働率","服务稳定性"],
 "Traffic %d / Capacity %d": ["트래픽 %d / 처리 용량 %d","通信量 %d / 処理能力 %d","流量 %d / 容量 %d"],
 "Lv.%d locked": ["Lv.%d 잠김","Lv.%d 未解放","Lv.%d 未解锁"],
 "Grow your facility to unlock higher levels.": ["시설을 확장하면 더 높은 레벨이 열려요.","施設を拡張して上位レベルを解放しましょう。","扩建设施以解锁更高等级。"],
 "Upgrade to Lv.%d · $%d": ["Lv.%d 업그레이드 · $%d","Lv.%d に強化 · $%d","升级至 Lv.%d · $%d"],
 "Strength %d → %d": ["성능 %d → %d","性能 %d → %d","性能 %d → %d"],
 "Strength %d → %d | Power %d → %d W | Upkeep $%d → $%d/day": ["성능 %d → %d | 전력 %d → %d W | 유지비 $%d → $%d/일","性能 %d → %d | 電力 %d → %d W | 維持費 $%d → $%d/日","性能 %d → %d | 功耗 %d → %d W | 维护费 $%d → $%d/天"],
 "Starts at Lv.1. Upgrade installed equipment up to Lv.5.": ["Lv.1부터 시작해요. 설치 후 Lv.5까지 업그레이드할 수 있어요.","Lv.1から開始。設置後にLv.5まで強化できます。","从Lv.1开始，安装后可升级至Lv.5。"],
 "Auto-connect new equipment": ["새 장비 자동 연결","新しい機器を自動接続","自动连接新设备"],
 "Capacity %d / Needed %d": ["처리 용량 %d / 필요 %d","処理能力 %d / 必要 %d","处理容量 %d / 所需 %d"],
 "Last day profit: $%d": ["어제 수익: $%d","前日の利益: $%d","昨日利润：$%d"],
 "Your first customer is waiting! Install the starter kit and earn $720/day plus $1000 upfront.": ["첫 고객이 기다려요! 기본 장비를 설치하면 하루 $720, 계약금 $1000을 받아요.","最初のお客様が待っています！基本機器を設置して日額$720と契約金$1000を得ましょう。","第一位客户在等你！安装入门设备，获得每天$720和$1000预付款。"],
 "Your first customer is live! Run a day to collect revenue.": ["첫 고객의 서비스가 시작됐어요! 하루를 운영하고 매출을 받으세요.","最初のサービスが稼働！1日運営して収益を得ましょう。","第一位客户的服务已上线！运营一天收取收入。"],
 "A busy launch is coming! Upgrade or pay to reduce traffic. Keep 95% uptime for two days to earn $700.": ["접속자가 몰려와요! 장비를 늘리거나 비용을 내고 접속을 줄이세요. 이틀간 95% 이상 가동하면 $700 보너스!","アクセスが急増！設備を増やすか、料金を払って通信を抑えましょう。2日間95%以上の稼働で$700。","访问高峰即将到来！升级设备或付费限流。两天保持95%在线率，赚取$700。"],
 "Handle the rush": ["접속 폭주 감당하기","アクセス急増に対応","应对流量高峰"],
 "More traffic, more risk. Add capacity first.": ["접속자가 많아 위험해요. 먼저 장비를 늘리세요.","アクセス増でリスクも増えます。先に設備を増やしましょう。","流量越大风险越高。请先扩容。"],
 "Limit traffic": ["접속량 줄이기","通信量を制限","限制流量"],
 "Pay to reduce the traffic spike.": ["비용을 내고 접속 폭주를 줄여요.","料金を払いアクセスの急増を抑えます。","付费减少流量高峰。"],
 "A shop wants to become your customer! Choose a price before day %d.": ["쇼핑몰이 고객이 되려 해요! %d일 차까지 가격을 제안하세요.","通販店が新規顧客に！%d日目までに価格を提案しましょう。","一家商店想成为你的客户！请在第%d天前报价。"],
 "Likely win": ["수주 유력","受注見込み","有望中标"],
 "Risky offer": ["수주 어려움","受注は難しい","中标困难"],
 "Upgrade first": ["장비 보강 필요","設備強化が必要","需要升级"],
 "Earn a profit and keep 95% uptime for three days in a row.": ["3일 연속 흑자와 95% 이상 가동률을 달성하세요.","3日連続で黒字と95%以上の稼働率を達成しましょう。","连续三天盈利并保持95%以上在线率。"],
 "New game": ["새 게임","ニューゲーム","新游戏"],
 "Continue": ["이어하기","続きから","继续游戏"],
 "Sandbox": ["샌드박스","サンドボックス","沙盒"],
 "Build a company from zero and grow into a global provider.": ["빈 전산실에서 창업하여 글로벌 데이터센터 기업으로 성장하세요.","ゼロから創業してグローバル事業者へ成長。","从零创业，成长为全球数据中心运营商。"],
 "Start founder journey": ["창업 모드 시작","創業モードを開始","开启创业模式"],
 "Founder journey": ["창업 성장 여정","創業の道","创业之旅"],
 "Found your company": ["회사 설립","会社を設立","创立公司"],
 "Build the first service": ["첫 서비스 구축","最初のサービスを構築","建设首个服务"],
 "First paying customer": ["첫 유료 고객","最初の有料顧客","首个付费客户"],
 "Launch-day traffic spike": ["출시일 트래픽 폭증","公開日のトラフィック急増","上线流量激增"],
 "Hire your first employee": ["첫 직원 채용","最初の従業員を採用","招聘首名员工"],
 "Compete for a retailer": ["온라인 쇼핑몰 입찰 경쟁","小売業者の入札競争","零售客户竞标"],
 "Prove profitable operations": ["흑자 운영 달성","黒字運営を達成","实现盈利运营"],
 "Regional provider unlocked": ["지역 데이터센터 기업으로 성장","地域プロバイダー解放","解锁区域服务商"],
 "Garage lease": ["소형 전산실 임대","ガレージ賃貸","车库租赁"],
 "Small suite lease": ["넓은 전산실 임대","小規模スイート賃貸","小型机房租赁"],
 "Company name": ["회사 이름","会社名","公司名称"],
 "Connect installed equipment": ["설치 장비 자동 연결","設置機器を自動接続","自动连接已安装设备"],
 "Install capacity upgrade": ["처리 용량 확장 패키지 설치","容量拡張パッケージを設置","安装容量扩展套件"],
 "Follow the founder journey in Overview.": ["운영 개요에서 창업 목표를 진행하세요.","運用概要で創業目標を進めてください。","在运营概览中完成创业目标。"],
 "Cash $%d · Upkeep $%d/day": ["보유 자금 $%d · 일일 유지비 $%d","現金 $%d・維持費 $%d/日","现金 $%d · 每日维护费 $%d"],
 "Connected capacity %d RPS · Demand %d RPS": ["연결된 처리량 %d RPS · 수요 %d RPS","接続容量 %d RPS・需要 %d RPS","连接容量 %d RPS · 需求 %d RPS"],
 "Choose a company name and lease. No equipment or customers yet.": ["회사 이름을 정하고 전산실을 임대하세요. 아직 장비와 고객이 없습니다.","会社名と賃貸施設を選択。機器も顧客もまだありません。","选择公司名称和租赁机房。暂无设备或客户。"],
 "Local web hosting: 350 RPS · $720/day · $1000 setup payment. Build and connect one server, database and uplink.": ["지역 웹 호스팅: 350 RPS · 일 $720 · 설치비 $1000. 서버, DB, 업링크를 각각 설치하고 연결하세요.","地域ウェブホスティング：350 RPS・日額$720・初期費$1000。サーバー、DB、アップリンクを接続。","本地网页托管：350 RPS · 每日$720 · 安装费$1000。安装并连接服务器、数据库和上行链路。"],
 "Install starter kit": ["초기 장비 패키지 설치","スターターキット設置","安装入门套件"],
 "Sign first customer": ["첫 고객 계약 체결","最初の顧客と契約","签约首个客户"],
 "Build manually": ["직접 배치하기","手動で配置","手动建造"],
 "Your first customer is live. Run the first service day and collect real revenue.": ["첫 고객의 서비스가 시작됐습니다. 하루 운영하고 실제 매출을 받으세요.","最初の顧客が稼働しました。初日の運用で収益を得ましょう。","首个客户已上线。运行第一天并获得实际收入。"],
 "Run first service day": ["첫 서비스 운영 시작","初日の運用開始","运行首日服务"],
 "Launch traffic can triple for two days. Expand capacity or pay to limit traffic. Two days at 95% uptime earn $700.": ["이틀 동안 트래픽이 3배까지 증가합니다. 용량을 늘리거나 유료 트래픽 제어를 선택하세요. 이틀 모두 가용성 95% 달성 시 $700 보상.","2日間トラフィックが3倍になります。容量増強か有料制御を選択。2日間稼働率95%で$700。","两天流量可能增至三倍。扩容或付费限流。两天可用率均达95%奖励$700。"],
 "Serve full traffic": ["전체 트래픽 처리","全トラフィックを処理","处理全部流量"],
 "Paid traffic shaping": ["유료 트래픽 제어","有料トラフィック制御","付费流量整形"],
 "Launch days %d/2 · SLA days %d/2": ["출시 운영 %d/2일 · SLA 달성 %d/2일","公開運用 %d/2日・SLA達成 %d/2日","上线运营 %d/2天 · SLA达标 %d/2天"],
 "Run launch day": ["출시 서비스 운영","公開日の運用","运行上线服务"],
 "Hire an operator to reduce wear and unlock the next contract.": ["운영 직원을 채용해 장비 마모를 줄이고 다음 계약을 준비하세요.","運用担当を採用して摩耗を減らし、次の契約を解放。","招聘运维人员以降低损耗并解锁下一份合同。"],
 "Hire operator": ["운영 직원 채용","運用担当を採用","招聘运维人员"],
 "Retailer tender: 650 extra RPS. Deadline day %d. Compare the fee, margin and rival score.": ["쇼핑몰 입찰: 추가 650 RPS. 마감 %d일차. 계약 단가, 예상 이익, 경쟁사 점수를 비교하세요.","小売入札：追加650 RPS。締切%d日目。料金、利益、競合スコアを比較。","零售竞标：额外650 RPS。截止第%d天。比较费用、利润和竞争得分。"],
 "Bid %d/%d · Net $%d/day": ["입찰 점수 %d/%d · 예상 순익 $%d/일","入札 %d/%d・純益 $%d/日","竞标 %d/%d · 净利润 $%d/天"],
 "Advance tender day": ["입찰 준비 하루 진행","入札準備を1日進める","推进竞标准备一天"],
 "Maintain at least 95% uptime and positive daily profit for 3 consecutive days.": ["가용성 95% 이상과 일일 흑자를 3일 연속 유지하세요.","稼働率95%以上と黒字を3日連続で維持。","连续3天保持可用率至少95%且盈利。"],
 "Stable profitable days %d/3": ["안정 흑자 운영 %d/3일","安定黒字 %d/3日","稳定盈利 %d/3天"],
 "Run service day": ["하루 서비스 운영","1日運用","运行一天服务"],
 "Regional provider unlocked! $2200 growth grant.": ["지역 데이터센터 기업으로 성장! 성장 지원금 $2200.","地域プロバイダー解放！成長助成金$2200。","区域服务商解锁！成长补贴$2200。"],
 "Advanced customers, strategy and facility design are now available.": ["고급 고객 계약, 경영 전략, 시설 설계 기능이 해금됐습니다.","高度な顧客、戦略、施設設計が解放されました。","高级客户、战略和设施设计现已解锁。"],
 "Explore customer market": ["신규 고객 시장 진출","顧客市場へ進む","探索客户市场"],
 "Your company is open. Build a service before the first day.": ["회사 설립 완료! 첫 영업 전에 서비스를 구축하세요.","会社開業！初日の前にサービスを構築。","公司成立！在首个运营日前建设服务。"],
 "First contract signed! $1000 setup payment received.": ["첫 계약 성공! 설치비 $1000 입금.","初契約成立！初期費$1000を受領。","首份合同签订！收到$1000安装费。"],
 "Launch in progress. Watch uptime and capacity.": ["출시 진행 중입니다. 가용성과 처리량을 확인하세요.","公開進行中。稼働率と容量を確認。","上线进行中。关注可用率和容量。"],
 "Launch alert! Decide how to handle two days of extra traffic.": ["출시 경보! 이틀간 증가하는 트래픽 대응 방식을 선택하세요.","公開警報！2日間の追加トラフィック対策を決定。","上线警报！决定如何应对两天额外流量。"],
 "Launch succeeded! $700 performance bonus.": ["출시 성공! 성과 보상 $700 지급.","公開成功！成果報酬$700。","上线成功！奖励$700。"],
 "Launch missed SLA. No bonus; improve before the next tender.": ["SLA 미달로 보상을 받지 못했습니다. 다음 입찰 전에 개선하세요.","SLA未達。報酬なし。次の入札までに改善。","SLA未达标，无奖励。下次竞标前改善。"],
 "Your first employee is ready. Prepare the retailer tender.": ["첫 직원 채용 완료! 쇼핑몰 입찰을 준비하세요.","最初の従業員が準備完了。小売入札へ。","首名员工就绪。准备零售竞标。"],
 "Retailer contract won! $1500 installation payment.": ["쇼핑몰 계약 수주! 설치비 $1500 입금.","小売契約獲得！設置費$1500。","赢得零售合同！收到$1500安装费。"],
 "Rival won the tender. Improve capacity or offer a lower price.": ["경쟁사가 수주했습니다. 처리량을 개선하거나 가격을 낮추세요.","競合が落札。容量増強か値下げを検討。","竞争对手中标。提高容量或降低报价。"],
 "Tender expired. A new retailer opportunity is available.": ["입찰이 마감됐습니다. 새로운 쇼핑몰 고객 기회가 열렸습니다.","入札期限切れ。新しい小売案件が到着。","竞标过期。新的零售机会已开放。"],
 "Founder journey started.": ["창업 여정을 시작했습니다.","創業の道を開始。","创业之旅开始。"],
 "Startup first customer signed.": ["첫 고객 계약을 체결했습니다.","最初の顧客と契約。","首个客户已签约。"],
 "Infrastructure design": ["인프라 설계","インフラ設計","基础设施设计"],
 "Enable infrastructure design": ["인프라 설계 활성화","インフラ設計を有効化","启用基础设施设计"],
 "Rack row planner": ["랙 열 배치","ラック列配置","机柜行规划"],
 "Rack front": ["랙 전면","ラック前面","机柜正面"],
 "Place rack row": ["랙 열 설치","ラック列を設置","安装机柜行"],
 "Auto-wire backbone / ToR": ["백본 / ToR 자동 연결","バックボーン / ToR 自動接続","自动连接骨干 / ToR"],
 "Cables added: %d": ["케이블 추가: %d","追加ケーブル：%d","新增线缆：%d"],
 "Physical layout": ["물리 배치","物理配置","物理布局"],
 "Hot / cold aisles": ["고온 / 저온 통로","ホット / コールド通路","冷热通道"],
 "Power supply": ["전력 공급","電力供給","供电"],
 "Network routes": ["네트워크 경로","ネットワーク経路","网络路径"],
 "Logical topology": ["논리 토폴로지","論理トポロジー","逻辑拓扑"],
 "SLA risk": ["SLA 위험","SLA リスク","SLA 风险"],
 "Plan rack rows and redundant network paths in sandbox or endless.": ["샌드박스 또는 무한 모드에서 랙 열과 이중화 경로를 설계하세요.","サンドボックスまたは無限モードでラック列と冗長経路を設計します。","在沙盒或无尽模式规划机柜行和冗余路径。"],
 "Racks %d · Aligned %d · Blocked %d": ["랙 %d · 정렬 %d · 차단 %d","ラック%d・整列%d・閉塞%d","机柜%d · 对齐%d · 阻塞%d"],
 "Backbone %d · ToR %d · Dual racks %d": ["백본 %d · ToR %d · 이중화 랙 %d","バックボーン%d・ToR%d・冗長ラック%d","骨干%d · ToR%d · 冗余机柜%d"],
 "Heat %.0f%% · Power %.0f%% · Network %.0f%%": ["발열 %.0f%% · 전력 %.0f%% · 네트워크 %.0f%%","発熱%.0f%%・電力%.0f%%・ネットワーク%.0f%%","发热%.0f%% · 电力%.0f%% · 网络%.0f%%"],
 "Rack row: %d × %s · $%d": ["랙 열: %d × %s · $%d","ラック列：%d × %s・$%d","机柜行：%d × %s · $%d"],
 "Infrastructure topology": ["인프라 토폴로지","インフラトポロジー","基础设施拓扑"],
 "Backbone / uplinks": ["백본 / 업링크","バックボーン / アップリンク","骨干 / 上行链路"],
 "ToR switches": ["ToR 스위치","ToR スイッチ","ToR 交换机"],
 "Logical summary: actual linked racks and uplinks": ["실제 랙 연결 및 업링크 요약","実接続ラックとアップリンクの概要","实际机柜连接与上行链路概要"],
 "Inspect affected equipment.": ["장애 장비를 점검하세요.","障害機器を点検してください。","请检查故障设备。"],
 "Services operating normally.": ["서비스 정상 운영 중.","サービス正常稼働中。","服务正常运行。"],
 "Expand capacity to restore SLA.": ["SLA 회복을 위해 처리 용량을 확충하세요.","SLA回復のため容量を増強してください。","扩充容量以恢复SLA。"],
 "Standby active": ["비상 대응 가동","緊急対応稼働","备用服务启动"],
 "$%d/day · %.0f%% SLA · %d RPS": ["$%d/일 · SLA %.0f%% · %d RPS","$%d/日・SLA %.0f%%・%d RPS","$%d/天 · SLA %.0f%% · %d RPS"],
 "Customer success desk": ["고객 유지 센터","顧客維持センター","客户成功中心"],
 "Renewals %d · Recovery credits %d": ["갱신 %d건 · 고객 보상 %d건","更新%d件・補償%d件","续约%d次 · 客户补偿%d次"],
 "Standby costs $90 per active day, plus $450 when deployed.": ["고객 운영일 $90, 비상 대응 시 추가 $450.","契約稼働日$90、緊急対応時追加$450。","客户服务日$90，紧急部署另加$450。"],
 "Last standby cost $%d": ["최근 비상 대응 비용 $%d","直近の待機費用 $%d","最近备用成本 $%d"],
 "Standby protection: ON": ["비상 대응: 켜짐","緊急対応：オン","备用保护：开启"],
 "Standby protection: OFF": ["비상 대응: 꺼짐","緊急対応：オフ","备用保护：关闭"],
 "Adds 6 kW emergency power, reduces traffic surges and hardware penalties. Does not stop cyber attacks.": ["비상 전력 6kW 공급, 트래픽 급증과 하드웨어 장애 완화. 사이버 공격은 차단하지 않습니다.","非常電力6kW、急増トラフィックと機器障害を軽減。サイバー攻撃は防ぎません。","增加6kW应急电力，缓解流量激增和硬件故障，不阻止网络攻击。"],
 "%d days left · SLA misses %d": ["남은 기간 %d일 · SLA 위반 %d일","残り%d日・SLA違反%d日","剩余%d天 · SLA违规%d天"],
 "Issue service credit $%d": ["고객 보상 $%d","サービス補償 $%d","服务补偿 $%d"],
 "Once per term. Clears the current consecutive miss, not the record or underlying outage.": ["계약 기간 중 한 번. 연속 위반만 초기화하며 위반 기록이나 장애는 유지됩니다.","契約期間中1回。連続違反のみ解除し、記録や障害は残ります。","每期一次。仅清除连续违规，不消除记录或故障。"],
 "Renewal scheduled": ["갱신 예정","更新予定","已安排续约"],
 "Renew at $%d/day": ["$%d/일에 갱신","$%d/日で更新","按$%d/日续约"],
 "Requires at most two missed SLA days, no current miss, and 15% capacity headroom.": ["SLA 위반 최대 2일, 현재 위반 없음, 처리 용량 15% 여유 필요.","SLA違反2日以内、現在の違反なし、処理容量15%の余裕が必要。","SLA违规最多2天，当前无违规，容量预留15%。"],
 "Customer at risk · Review service recovery": ["고객 이탈 위험 · 복구 방안 확인","顧客離脱リスク・復旧策を確認","客户流失风险 · 查看恢复方案"],
 "Customer renewal due · Review in Clients": ["고객 갱신 예정 · 고객 메뉴 확인","顧客更新期限・顧客メニュー","客户即将续约 · 查看客户"],
 "Review at-risk accounts and resolve SLA problems.": ["이탈 위험 고객을 확인하고 SLA 문제를 해결하세요.","離脱リスクのある顧客とSLA問題を確認しましょう。","查看风险客户并解决SLA问题。"],
 "Review renewal offers before the current terms end.": ["현재 계약 만료 전 갱신 제안을 확인하세요.","現契約終了前に更新提案を確認しましょう。","在当前合同到期前查看续约报价。"],
 "Customer service credit issued": ["고객 보상 완료","顧客補償完了","已发放客户补偿"],
 "Customer lease renewed": ["고객 계약 갱신 완료","顧客契約更新完了","客户合同已续约"],
 "9x9 facility · 3 completed customer leases · 3200 RPS · 80 reputation · 5 profitable days at 99% uptime": ["9×9 시설 · 고객 계약 3건 완료 · 3200 RPS · 평판 80 · 가용성 99%에서 흑자 5일","9×9施設・顧客契約3件完了・3200 RPS・評判80・稼働率99%で黒字5日","9×9设施 · 完成3份客户合同 · 3200 RPS · 声誉80 · 可用性99%下盈利5天"],
 "Win a competitive customer bid": ["고객 입찰 수주","顧客入札を受注","赢得客户竞标"],
 "Open Clients, prepare capacity and win a customer bid.": ["고객 메뉴에서 용량을 준비하고 입찰을 수주하세요.","顧客メニューで容量を確保し入札を受注しましょう。","打开客户菜单，准备容量并赢得竞标。"],
 "Cloud market access %.0f%% · Completed leases %d": ["클라우드 시장 접근 %.0f%% · 완료 계약 %d건","クラウド市場アクセス%.0f%%・完了契約%d件","云市场准入%.0f%% · 已完成合同%d份"],
 "Forecast peak %d RPS · Available %d RPS": ["예상 최대 %d RPS · 가용 %d RPS","予測ピーク%d RPS・利用可能%d RPS","预计峰值%d RPS · 可用%d RPS"],
 "Add connected capacity before bidding.": ["입찰 전 연결된 처리 용량을 확충하세요.","入札前に接続済み容量を増やしましょう。","竞标前增加已连接的容量。"],
 "Prepare required security or GPU equipment.": ["필요한 보안 또는 GPU 장비를 준비하세요.","必要なセキュリティ・GPU設備を準備しましょう。","准备所需安全或GPU设备。"],
 "First customer milestone · $1800": ["첫 고객 목표 · $1800","初顧客目標・$1800","首个客户里程碑 · $1800"],
 "Hire one employee": ["직원 한 명 고용","社員1人を雇用","雇用一名员工"],
 "Complete one customer lease": ["고객 계약 한 건 완료","顧客契約1件を完了","完成一份客户合同"],
 "Tender expires on day %d · Specialization bid points %+d": ["입찰 마감 %d일차 · 특화 입찰 점수 %+d","入札期限%d日目・専門入札点 %+d","招标截止第%d天 · 专精竞标分 %+d"],
 "Tender expired": ["입찰 기간 만료","入札期限切れ","招标已过期"],
 "Missed tenders %d": ["놓친 입찰 %d건","逃した入札%d件","错过招标%d次"],
 "Wins %d": ["수주 %d건","受注%d件","中标%d次"],
 "No sector advantage": ["업종 특화 없음","業種特化なし","无行业优势"],
 "Web hosting bids +14 · VM/storage revenue +18%": ["호스팅 입찰 +14 · VM/스토리지 매출 +18%","ホスティング入札+14・VM/ストレージ売上+18%","托管竞标+14 · VM/存储收入+18%"],
 "Finance bids +14 · DB/Kubernetes revenue +18%": ["금융 입찰 +14 · DB/Kubernetes 매출 +18%","金融入札+14・DB/Kubernetes売上+18%","金融竞标+14 · DB/Kubernetes收入+18%"],
 "AI bids +14 · AI service revenue +22%": ["AI 입찰 +14 · AI 서비스 매출 +22%","AI入札+14・AIサービス売上+22%","AI竞标+14 · AI服务收入+22%"],
 "Expansion overhead $%d/day": ["시설 확장 운영비 $%d/일","施設拡張経費 $%d/日","设施扩张费用 $%d/天"],
 "Strategy": ["전략","戦略","战略"],
 "Strategy headquarters": ["전략 본부","戦略本部","战略总部"],
 "Enable strategic rules": ["전략 규칙 활성화","戦略ルールを有効化","启用战略规则"],
 "Facility design": ["시설 설계","施設設計","设施设计"],
 "Inspect heat map": ["열 지도 확인","熱マップを確認","查看热图"],
 "Business specialization": ["사업 특화","事業特化","业务专精"],
 "Boardroom decisions": ["경영 회의","経営会議","董事会决策"],
 "Career roadmap": ["성장 로드맵","成長ロードマップ","发展路线图"],
 "Enable for layout efficiency, career decisions and strategic goals.": ["배치 효율, 경영 선택 및 전략 목표를 활성화합니다.","配置効率、経営判断、戦略目標を有効にします。","启用布局效率、经营决策和战略目标。"],
 "Certified employees %d · Stable profitable days %d": ["인증 직원 %d명 · 안정 흑자 %d일","認定社員%d人・安定黒字%d日","认证员工%d人 · 稳定盈利%d天"],
 "Training: %s · %d days": ["교육: %s · %d일","研修：%s・%d日","培训：%s · %d天"],
 "Rack heat %.0f%% · Layout power %.0f%%": ["랙 발열 %.0f%% · 배치 전력 %.0f%%","ラック熱 %.0f%%・配置電力 %.0f%%","机架热量 %.0f%% · 布局电力 %.0f%%"],
 "Hotspots %d · Cooled racks %d/%d": ["과열 지점 %d · 냉각 랙 %d/%d","ホットスポット%d・冷却ラック%d/%d","热点%d · 冷却机架%d/%d"],
 "Leave aisles and place cooling next to hot equipment.": ["통로를 확보하고 발열 장비 옆에 냉각기를 배치하세요.","通路を空け、発熱機器の隣に冷却設備を置きましょう。","留出通道并在发热设备旁放置冷却装置。"],
 "Heat map: red hotspots · amber normal · teal cooled": ["열 지도: 빨강 과열 · 주황 일반 · 청록 냉각","熱マップ：赤は高温・橙は通常・青緑は冷却","热图：红色热点 · 橙色正常 · 青色冷却"],
 "Independent operator": ["균형 경영","独立運営","均衡运营"],
 "Efficient hosting": ["고효율 호스팅","高効率ホスティング","高效托管"],
 "Trusted infrastructure": ["고신뢰 인프라","高信頼インフラ","可信基础设施"],
 "AI specialist": ["AI 전문 기업","AI専門企業","AI专营企业"],
 "Balanced operations; no specialization bonus or penalty.": ["특화 보너스와 패널티 없는 균형 운영.","特化のボーナスやペナルティなし。","无专精加成或惩罚的均衡运营。"],
 "12% lower power draw, 8% less general compute, weaker GPU output.": ["전력 12% 절감, 범용 처리량 8% 감소, GPU 성능 감소.","電力12%減、汎用処理8%減、GPU性能低下。","电耗降低12%，通用计算降低8%，GPU输出降低。"],
 "Two extra security skill points, 8% higher power draw.": ["보안 능력 +2, 전력 소비 8% 증가.","セキュリティ能力+2、電力8%増。","安全技能+2，电耗增加8%。"],
 "25% more GPU output and faster research, 12% more power and 10% less general compute.": ["GPU 성능 25% 증가 및 연구 가속, 전력 12% 증가, 범용 처리량 10% 감소.","GPU性能25%増、研究加速、電力12%増、汎用処理10%減。","GPU输出增加25%，研究加速，电耗增加12%，通用计算降低10%。"],
 "Switch $1000": ["전환 $1000","切替 $1000","切换 $1000"],
 "The summer heatwave": ["여름 폭염","夏の猛暑","夏季热浪"],
 "A forecast warns of unusually hot weather. Rent cooling or conserve power and accept lower throughput.": ["이례적인 폭염이 예상됩니다. 냉각기를 임대하거나 처리량을 낮추세요.","猛暑の予報。冷却設備を借りるか処理量を下げましょう。","异常高温预报。租用冷却设备或降低吞吐量。"],
 "Rent cooling": ["냉각기 임대","冷却設備を借りる","租用冷却设备"],
 "Reduce workload": ["부하 축소","負荷を減らす","降低负载"],
 "A customer's big launch": ["고객의 대규모 출시","顧客の大型リリース","客户大型发布"],
 "A studio needs emergency capacity. Invest in temporary compute or decline the surge.": ["고객이 긴급 용량을 요청합니다. 임시 서버에 투자하거나 요청을 거절하세요.","顧客が緊急容量を要求。一時的な処理能力に投資するか断りましょう。","客户需要紧急容量。投资临时计算资源或拒绝。"],
 "Rent compute": ["서버 임대","計算資源を借りる","租用计算资源"],
 "Decline surge": ["요청 거절","追加需要を断る","拒绝需求"],
 "The security audit": ["보안 감사","セキュリティ監査","安全审计"],
 "A customer asks for a third-party review. Pay for hardening or rely on internal defenses.": ["고객이 외부 감사를 요청합니다. 보안 강화에 투자하거나 내부 방어에 의존하세요.","顧客が外部監査を要求。強化に投資するか内部防御に頼りましょう。","客户要求第三方审计。投资安全加固或依靠内部防御。"],
 "Fund hardening": ["보안 강화 투자","セキュリティ強化","投资安全加固"],
 "Internal review": ["내부 검토","内部レビュー","内部审查"],
 "Choose before advancing; otherwise the free option is used.": ["다음 날 전 선택하세요. 미선택 시 무료 방안이 적용됩니다.","翌日までに選択。未選択時は無料案が適用されます。","推进前选择，否则采用免费方案。"],
 "Renting adds 300 RPS and up to $500/day revenue.": ["임대 시 300 RPS 추가, 최대 $500/일 매출.","レンタルで300 RPS追加、最大$500/日の売上。","租用增加300 RPS及最高$500/日收入。"],
 "Days remaining %d · Successful days %d/2": ["남은 기간 %d일 · 성공 일수 %d/2","残り%d日・成功%d/2日","剩余%d天 · 成功%d/2天"],
 "Next boardroom decision: day %d": ["다음 경영 회의: %d일차","次回経営会議：%d日目","下次董事会：第%d天"],
 "Story objective achieved": ["이벤트 목표 달성","イベント目標達成","事件目标达成"],
 "Story objective missed": ["이벤트 목표 실패","イベント目標未達","事件目标未达成"],
 "Foundation: 7 stable days and 2 market wins": ["기반: 안정 흑자 7일 및 입찰 2건","基盤：安定黒字7日・受注2件","基础：稳定盈利7天及中标2份"],
 "Specialist: 2 certified staff, 2 story wins and $15000 customer net": ["특화: 인증 직원 2명, 이벤트 성공 2회, 고객 순수입 $15000","専門：認定社員2人、イベント成功2回、顧客純収入$15000","专精：认证员工2名、事件成功2次、客户净收入$15000"],
 "International: 2 equipped regions and $50000 cloud profit at 98% SLA": ["글로벌: 장비 갖춘 해외 거점 2개, SLA 98% 및 클라우드 이익 $50000","国際：設備のある2地域、SLA98%、クラウド利益$50000","国际：2个已装备地区、SLA98%及云利润$50000"],
 "Legacy: all earlier goals, 90 stable days and $100000 cash": ["최종: 이전 목표 모두 달성, 안정 흑자 90일, 현금 $100000","最終：全前段目標、安定黒字90日、現金$100000","最终：全部前置目标、稳定盈利90天、现金$100000"],
 "Milestones %d/4": ["성장 목표 %d/4","成長目標%d/4","里程碑%d/4"],
 "Certified": ["인증 완료","認定済み","已认证"],
 "Train employee  $700": ["직원 교육 $700","社員研修 $700","员工培训 $700"],
 "Specialization research bonus +%d": ["특화 연구 보너스 +%d","専門研究ボーナス+%d","专精研究加成+%d"],
 "Regional capacity %.0f%% · Base site cost %.0f%%": ["지역 용량 %.0f%% · 기본 거점 비용 %.0f%%","地域容量 %.0f%%・拠点基本費用 %.0f%%","地区容量 %.0f%% · 基础站点成本 %.0f%%"],
 "Story decision · Review in Strategy": ["경영 선택 · 전략 메뉴 확인","経営判断・戦略メニュー","经营决策 · 查看战略"],
 "Recommended next action": ["추천 다음 행동","おすすめの次の行動","推荐下一步"],
 "Review objectives and plan your next investment.": ["목표를 확인하고 다음 투자를 계획하세요.","目標を確認し次の投資を計画しましょう。","查看目标并规划下一笔投资。"],
 "A boardroom decision needs your attention.": ["경영 회의에서 선택이 필요합니다.","経営会議で判断が必要です。","董事会需要您做出决策。"],
 "Contain the incident before buying more servers.": ["서버 추가 구매 전에 장애를 차단하세요.","サーバーを買う前に障害を封じ込めましょう。","购买更多服务器前先控制事件。"],
 "Add generation before adding more compute.": ["서버 증설 전에 발전 용량을 확보하세요.","処理設備の追加前に発電容量を増やしましょう。","增加计算设备前先增加发电容量。"],
 "Cooling is limiting capacity. Place a cooling unit.": ["냉각이 처리량을 제한합니다. 냉각기를 배치하세요.","冷却が処理量を制限しています。冷却設備を配置しましょう。","冷却限制了容量，请放置冷却设备。"],
 "Hot racks detected. Inspect the local heat map.": ["고온 랙이 감지되었습니다. 열 지도를 확인하세요.","高温ラックを検出。熱マップを確認しましょう。","检测到高温机架，请查看热图。"],
 "Prepare 15% traffic headroom before taking another client.": ["신규 고객 전 15% 트래픽 여유를 확보하세요.","新規顧客の前に15%の処理余裕を確保しましょう。","接纳新客户前保留15%流量余量。"],
 "Compare customer bids, expected income and penalties.": ["고객 입찰, 예상 수입 및 위약금을 비교하세요.","入札、予想収入、違約金を比較しましょう。","比较竞标、预期收入和罚款。"],
 "Choose a business specialization to shape your company.": ["회사의 방향을 정할 사업 특화를 선택하세요.","会社の方向性を決める事業特化を選びましょう。","选择业务专精来决定公司方向。"],
 "Hire staff to reduce wear and prepare for research.": ["마모를 줄이고 연구를 준비할 직원을 고용하세요.","摩耗を減らし研究に備える社員を雇いましょう。","雇用员工减少磨损并准备研究。"],
 "Market & financing": ["시장·재무","市場・財務","市场与财务"],
 "Enable dynamic economy": ["변동 경제 활성화","変動経済を有効化","启用动态经济"],
 "Stable market": ["안정 시장","安定市場","稳定市场"],
 "Energy price surge": ["전력 요금 급등","電力価格急騰","电价飙升"],
 "AI investment boom": ["AI 투자 호황","AI投資ブーム","AI投资热潮"],
 "Price war": ["가격 경쟁 심화","価格競争","价格战"],
 "Working capital loan": ["운영자금 대출","運転資金ローン","营运资金贷款"],
 "Expansion loan": ["시설 확장 대출","設備拡張ローン","扩建贷款"],
 "Repay outstanding loan": ["대출 잔액 상환","残債を返済","偿还贷款余额"],
 "%d days · %.1f%% daily interest": ["%d일 · 일일 이자율 %.1f%%","%d日・日利 %.1f%%","%d天 · 日利率 %.1f%%"],
 "Energy price %.0f%%": ["전력 요금 %.0f%%","電力料金 %.0f%%","电价 %.0f%%"],
 "Next market shift: day %d": ["다음 시장 변화: %d일차","次の市場変化：%d日目","下次市场变化：第%d天"],
 "Outstanding debt $%d · %d days left": ["대출 잔액 $%d · %d일 남음","残債 $%d・残り%d日","贷款余额 $%d · 剩余%d天"],
 "Next principal $%d + interest $%d": ["다음 원금 $%d + 이자 $%d","次回元金 $%d＋利息 $%d","下期本金 $%d + 利息 $%d"],
 "Last cashflow: principal $%d · interest $%d": ["최근 상환: 원금 $%d · 이자 $%d","直近返済：元金 $%d・利息 $%d","最近还款：本金 $%d · 利息 $%d"],
 "Rival customer contracts": ["경쟁사 고객 계약","競合の顧客契約","竞争对手客户合同"],
 "%d wins · %d RPS reserved": ["수주 %d건 · 예약 %d RPS","受注%d件・予約%d RPS","中标%d份 · 预留%d RPS"],
 "Competing bid: %s · $%d/day": ["경쟁 입찰: %s · $%d/일","競合入札：%s・$%d/日","竞争报价：%s · $%d/天"],
 "Competitive customer market": ["고객 입찰 시장","顧客入札市場","客户竞标市场"],
 "Open customer market": ["고객 시장 개설","顧客市場を開設","开启客户市场"],
 "New customer tender · Review in Clients": ["신규 고객 입찰 · 고객 메뉴 확인","新規顧客入札・顧客メニュー","新客户招标 · 查看客户菜单"],
 "Budget web hosting": ["저가 웹 호스팅","低価格ウェブホスティング","低价网站托管"],
 "E-commerce platform": ["전자상거래 플랫폼","電子商取引プラットフォーム","电子商务平台"],
 "Financial services": ["금융 서비스","金融サービス","金融服务"],
 "AI inference customer": ["AI 추론 고객","AI推論顧客","AI推理客户"],
 "Pass on tender": ["입찰 포기","入札見送り","放弃竞标"],
 "Next tender: day %d": ["다음 입찰: %d일차","次の入札：%d日目","下次招标：第%d天"],
 "%d RPS · %.0f%% SLA · %d days": ["%d RPS · SLA %.0f%% · %d일","%d RPS・SLA %.0f%%・%d日","%d RPS · SLA %.0f%% · %d天"],
 "Required reputation %d · Security %d · GPU %d": ["요구 평판 %d · 보안 %d · GPU %d","必要評判 %d・セキュリティ %d・GPU %d","要求声誉 %d · 安全 %d · GPU %d"],
 "Bid %d/%d · %s": ["입찰 %d/%d · %s","入札 %d/%d・%s","竞标 %d/%d · %s"],
 "Likely loss": ["수주 실패","受注不可","无法中标"],
 "Not eligible": ["조건 미충족","条件未達","不满足条件"],
 "Peak demand %d RPS · Daily penalty $%d": ["최대 수요 %d RPS · 일일 위약금 $%d","ピーク需要 %d RPS・日次違約金 $%d","峰值需求 %d RPS · 每日罚金 $%d"],
 "Market bid won": ["입찰 수주 성공","入札受注成功","竞标成功"],
 "Market bid lost to competitor": ["경쟁사에 입찰 패배","競合に入札敗北","竞标输给竞争对手"],
 "Customer left after two SLA failures": ["SLA 2회 연속 미달로 고객 이탈","SLA連続2回未達で顧客離脱","连续两次SLA未达标导致客户流失"],
 "Customer lease completed": ["고객 계약 종료","顧客契約満了","客户合同到期"],
 "Won %d · Lost %d · Churn %d": ["수주 %d · 패배 %d · 이탈 %d","受注 %d・敗北 %d・離脱 %d","中标 %d · 失败 %d · 流失 %d"],
 "Active customers %d/%d · Net $%d/day": ["운영 고객 %d/%d · 순수입 $%d/일","契約顧客 %d/%d・純収入 $%d/日","在约客户 %d/%d · 净收入 $%d/天"],
 "Customer net lifetime $%d": ["고객 누적 순수입 $%d","顧客累積純収入 $%d","客户累计净收入 $%d"],
 "%d days left · %d/2 SLA misses": ["%d일 남음 · SLA 미달 %d/2","残り%d日・SLA未達 %d/2","剩余%d天 · SLA未达 %d/2"],
 "Two consecutive SLA misses lose the customer.": ["SLA 2회 연속 미달 시 고객을 잃습니다.","SLAを連続2回満たさないと顧客を失います。","连续两次SLA未达标将失去客户。"],
 "Operate": ["운영","運営","运营"],
 "Build & grow": ["건설·성장","建設・成長","建设与发展"],
 "Progress": ["성장 기록","進捗","进度"],
 "Run the business and respond to incidents.": ["사업 운영 및 장애 대응","事業運営と障害対応","运营及故障响应"],
 "Develop your facilities, staff and technology.": ["시설·직원·기술 개발","施設・人員・技術の開発","发展设施、员工和技术"],
 "Track objectives and operating history.": ["목표 및 운영 이력 확인","目標と運営履歴を確認","查看目标和运营记录"],
 "Management decisions": ["경영 의사결정","経営判断","经营决策"],
 "Management decision · Review in Overview": ["경영 의사결정 · 운영 현황 확인","経営判断・概要で確認","经营决策 · 查看概览"],
 "Maintenance window": ["계획 유지보수","計画保守","计划维护"],
 "Efficiency challenge": ["에너지 효율 도전","省エネチャレンジ","能效挑战"],
 "Security assurance": ["보안 품질 보증","セキュリティ保証","安全保障"],
 "A client will pay for a planned resilience upgrade. Commit to reducing wear without interrupting service.": ["고객이 안정성 개선에 보상합니다. 서비스 중단 없이 장비 마모도를 낮추세요.","顧客は耐障害性の改善に報酬を支払います。サービスを止めずに摩耗を抑えましょう。","客户为可靠性升级提供奖励，请在不中断服务的情况下减少磨损。"],
 "An energy partner offers a grant if your campus maintains power and cooling headroom.": ["전력과 냉각에 여유 용량을 확보하면 지원금을 받습니다.","電力と冷却に余裕を確保すると助成金が得られます。","保持电力和冷却余量即可获得补助。"],
 "An enterprise buyer requests a secure, incident-free hosting period with a connected firewall.": ["기업 고객이 연결된 방화벽과 보안 사고 없는 운영을 요구합니다.","企業顧客は接続済みファイアウォールと安全な運営を求めています。","企业客户要求连接防火墙并保持无安全事件运营。"],
 "Commit": ["투자 결정","投資を決定","确认投资"],
 "Next decision: day %d": ["다음 결정: %d일차","次の判断：%d日目","下次决策：第%d天"],
 "Cost $%d · Reward $%d · %d days": ["비용 $%d · 보상 $%d · %d일","費用 $%d・報酬 $%d・%d日","成本 $%d · 奖励 $%d · %d天"],
 "Required availability %.0f%%": ["요구 가용성 %.0f%%","必要可用性 %.0f%%","要求可用性 %.0f%%"],
 "Condition met": ["조건 충족","条件達成","条件满足"],
 "Condition not met": ["조건 미충족","条件未達","条件未满足"],
 "Investment is lost if a daily requirement fails.": ["하루라도 조건 미충족 시 투자금을 잃습니다.","1日でも条件を満たさないと投資金を失います。","任一天不满足条件即损失投资。"],
 "Management decision failed": ["경영 결정 실패","経営判断失敗","经营决策失败"],
 "Management decision completed": ["경영 결정 성공","経営判断成功","经营决策成功"],
 "Review company": ["회사 운영 현황 보기","会社の状況を確認","查看公司"],
 "Play demo chapter": ["체험판 챕터 플레이","体験版をプレイ","试玩章节"],
 "Demo complete. Thank you for playing!": ["체험판 완료. 플레이해 주셔서 감사합니다!","体験版クリア。プレイありがとうございます！","试玩完成，感谢游玩！"],
 "Local achievements: %d/%d": ["로컬 업적: %d/%d","ローカル実績：%d/%d","本地成就：%d/%d"],
 "Graphics quality": ["그래픽 품질","グラフィック品質","画质"],
 "Low": ["낮음","低","低"],
 "Balanced": ["균형","標準","均衡"],
 "High": ["높음","高","高"],
 "Premium contracts": ["프리미엄 계약","プレミアム契約","高级合同"],
 "Accept bid": ["계약 수락","入札を受諾","接受合同"],
 "Skip bid": ["건너뛰기","見送る","跳过合同"],
 "Next bid: day %d": ["다음 계약: %d일차","次の入札：%d日目","下次合同：第%d天"],
 "Indie game launch": ["인디 게임 출시","インディーゲーム発売","独立游戏上线"],
 "Retail flash sale": ["유통 특가 행사","小売セール","零售促销"],
 "Bank continuity audit": ["은행 업무 연속성 감사","銀行の継続性監査","银行业务连续性审计"],
 "AI inference lease": ["AI 추론 임대","AI推論リース","AI推理租赁"],
 "International streaming": ["글로벌 스트리밍","国際ストリーミング","全球流媒体"],
 "A studio needs spare capacity for a launch window.": ["게임 출시 기간에 여유 처리 용량이 필요합니다.","発売期間の余剰容量が必要です。","上线期间需要额外容量。"],
 "A retailer needs dependable service for a promotion.": ["유통사가 행사 기간의 안정적인 서비스를 요청합니다.","販促期間の安定サービスが必要です。","促销期间需要稳定服务。"],
 "A bank demands high availability throughout its audit.": ["은행이 감사 기간 내내 높은 가용성을 요구합니다.","監査期間中の高可用性が求められます。","审计期间要求高可用性。"],
 "An AI customer requires connected GPUs and reliable hosting.": ["AI 고객이 연결된 GPU와 안정적인 호스팅을 요구합니다.","接続GPUと安定したホスティングが必要です。","需要联网GPU与可靠托管。"],
 "A global client requires two equipped regions and spare capacity.": ["글로벌 고객이 장비를 갖춘 해외 거점 2곳과 여유 용량을 요구합니다.","設備のある2拠点と余剰容量が必要です。","需要两个有设备的区域与额外容量。"],
 "Added %d RPS · SLA %.0f%% · %d days": ["추가 %d RPS · SLA %.0f%% · %d일","追加 %d RPS・SLA %.0f%%・%d日","新增 %d RPS · SLA %.0f%% · %d天"],
 "Bond $%d · Net reward $%d": ["보증금 $%d · 순보상 $%d","保証金 $%d・純報酬 $%d","保证金 $%d · 净奖励 $%d"],
 "Required %d RPS / available %d RPS": ["권장 %d RPS / 현재 %d RPS","推奨 %d RPS / 現在 %d RPS","建议 %d RPS / 当前 %d RPS"],
 "GPU %d · Equipped regions %d": ["GPU %d · 장비 설치 거점 %d","GPU %d・設備拠点 %d","GPU %d · 配备区域 %d"],
 "Bond is lost if any daily SLA or equipment requirement fails.": ["하루라도 SLA 또는 장비 조건을 위반하면 보증금을 잃습니다.","SLAか設備条件を一日でも満たさないと保証金を失います。","任一天未满足SLA或设备要求即损失保证金。"],
 "Won %d · Failed %d · Net rewards $%d": ["성공 %d · 실패 %d · 순보상 $%d","成功 %d・失敗 %d・純報酬 $%d","成功 %d · 失败 %d · 净奖励 $%d"],
 "Premium contract failed · Bond forfeited": ["프리미엄 계약 실패 · 보증금 몰수","契約失敗・保証金没収","合同失败 · 保证金没收"],
 "Premium contract completed · Bond returned": ["프리미엄 계약 성공 · 보증금 반환","契約完了・保証金返還","合同完成 · 保证金退还"],
 "Premium contract · Review in Clients": ["프리미엄 계약 · 고객 메뉴 확인","プレミアム契約・顧客メニュー","高级合同 · 查看客户菜单"],
 "Career awards: %d/%d": ["경력 업적: %d/%d","キャリア実績：%d/%d","生涯成就：%d/%d"],
 "First enterprise bid": ["첫 기업 계약","初の企業入札","首次企业合同"],
 "Trusted supplier": ["신뢰받는 공급사","信頼される供給者","可信供应商"],
 "Diversified portfolio": ["다각화 포트폴리오","多角化ポートフォリオ","多元化组合"],
 "Contract specialist": ["계약 전문가","契約スペシャリスト","合同专家"],
 "Reliable partner": ["신뢰의 파트너","信頼のパートナー","可靠伙伴"],
 "Long-term operator": ["장기 운영자","長期運営者","长期运营者"],
 "Complete one premium contract.": ["프리미엄 계약 1건 완료","契約を1件完了","完成1份高级合同"],
 "Complete five premium contracts.": ["프리미엄 계약 5건 완료","契約を5件完了","完成5份高级合同"],
 "Complete every premium contract type.": ["모든 프리미엄 계약 종류 완료","全契約タイプを完了","完成全部合同类型"],
 "Earn $50,000 in net contract rewards.": ["순계약 보상 $50,000 달성","純報酬 $50,000 達成","净合同奖励达$50,000"],
 "Complete three premium contracts consecutively.": ["프리미엄 계약 3건 연속 성공","契約3件を連続成功","连续完成3份合同"],
 "Reach day 100 with positive cash.": ["현금 흑자로 100일 도달","現金黒字で100日目到達","现金为正到达第100天"],
 "Completion medal: %s": ["완료 메달: %s","クリアメダル：%s","通关奖牌：%s"],
 "Bronze": ["동메달","銅","铜牌"],
 "Silver": ["은메달","銀","银牌"],
 "Gold": ["금메달","金","金牌"],
 "Industrial district": ["산업 단지","工業地区","工业园区"],
 "Metro technology park": ["도심 테크노파크","都市テクノパーク","城市科技园"],
 "Energy campus": ["에너지 캠퍼스","エネルギー拠点","能源园区"],
 "Secure research site": ["보안 연구 시설","セキュリティ研究拠点","安全研究基地"],
 "AI research campus": ["AI 연구 캠퍼스","AI研究拠点","AI研究园区"],
 "Global cloud headquarters": ["글로벌 클라우드 본부","グローバルクラウド本部","全球云总部"],
 "Independent campus": ["독립 데이터센터","独立データセンター","独立数据中心"],
 "Expansion district": ["확장 단지","拡張地区","扩建园区"],
 "Starter facility": ["초기 시설","小規模施設","初始设施"],
 "Regional facility": ["지역 거점","地域拠点","区域设施"],
 "Enterprise campus": ["기업형 캠퍼스","企業キャンパス","企业园区"],
 "Capacity %d RPS": ["처리 용량 %d RPS","処理容量 %d RPS","处理容量 %d RPS"],
 "A studio wants reliable hosting. Hire an operator and establish a profitable business before expanding.": ["스튜디오가 안정적인 호스팅을 요청합니다. 운영 직원을 채용하고 안정적인 수익을 만드세요.","スタジオが安定ホスティングを希望。運用員を雇い黒字経営を確立しよう。","工作室需要可靠托管。雇用运维人员并建立盈利业务。"],
 "An AI laboratory needs real training capacity. Build a GPU facility and keep paid training workloads running.": ["AI 연구소가 학습 인프라를 요청합니다. GPU 시설을 구축하고 유료 학습 서비스를 안정적으로 운영하세요.","AI研究所が学習容量を要求。GPU施設を建て有料学習を安定運用しよう。","AI实验室需要训练容量。建设GPU设施并稳定提供付费训练服务。"],
 "Investors expect an international cloud provider. Equip regional facilities, staff a control room and prove sustained cloud profit.": ["투자자들은 글로벌 클라우드 기업을 기대합니다. 해외 시설과 관제실을 구축하고 지속적인 클라우드 흑자를 증명하세요.","投資家は国際クラウド企業を期待。海外拠点とSOCを整え継続黒字を証明しよう。","投资者期待国际云服务商。建设区域设施和SOC并证明持续盈利。"],
 "Incident active · Review operations": ["장애 진행 중 · 운영 상태 확인","障害発生中・運用状況確認","事件进行中 · 查看运行状态"],
 "Long-term growth": ["장기 성장 목표","長期成長目標","长期成长目标"],
 "Regional campus": ["지역 캠퍼스","地域キャンパス","区域园区"],
 "10×10, 4 staff, office and SOC": ["10×10 · 직원 4명 · 사무실·관제실","10×10・従業員4名・事務室とSOC","10×10 · 4名员工 · 办公室与SOC"],
 "Global network": ["글로벌 네트워크","グローバルネットワーク","全球网络"],
 "3 level-3 regions with compute modules": ["컴퓨팅 장비를 갖춘 3단계 지역 3곳","計算設備のあるレベル3拠点3つ","3个配备计算模块的3级区域"],
 "AI infrastructure": ["AI 인프라","AIインフラ","AI基础设施"],
 "2 online GPUs, 2 liquid units, paid inference at 95% SLA": ["연결 GPU 2개 · 수랭 2개 · 유료 추론 SLA 95%","接続GPU2台・液冷2台・有料推論SLA95%","联网GPU 2台 · 液冷2台 · 付费推理SLA 95%"],
 "Cloud empire": ["클라우드 제국","クラウド帝国","云帝国"],
 "12×12, 6 staff, break room and 100 profitable cloud days": ["12×12 · 직원 6명 · 휴게실 · 클라우드 흑자 100일","12×12・従業員6名・休憩室・クラウド黒字100日","12×12 · 6名员工 · 休息室 · 云盈利100天"],
 "Available in sandbox and endless.": ["샌드박스 및 무한 모드에서 이용 가능.","サンドボックスとエンドレスで利用可能。","可在沙盒和无尽模式使用。"],
 "Expand to 6×6, hire operations staff, sign 2 clients and sustain 3 profitable days.": ["6×6 확장, 운영 직원 채용, 고객 2곳, 3일 연속 안정 흑자 달성.","6×6に拡張、運用スタッフ雇用、顧客2社、安定黒字3日。","扩展至6×6、雇用运维员工、2个客户、连续3天稳定盈利。"],
 "Recover from the surge, reach 3400 RPS, 3 clients and 4 stable days.": ["폭증 복구 후 3400 RPS, 고객 3곳, 안정 운영 4일 달성.","急増から復旧し3400 RPS、顧客3社、安定4日。","恢复流量峰值后达到3400 RPS、3个客户、稳定4天。"],
 "Install a generator and UPS; survive 2 outage days at 90%, then sustain 3 stable days.": ["발전기와 UPS 설치, 정전 중 90% 이상 2일, 이후 안정 운영 3일.","発電機とUPSを設置、停電中90%以上2日、その後安定3日。","安装发电机和UPS，停电期间90%以上2天，随后稳定3天。"],
 "Recover all compromised devices, employ security staff and build a SOC; sustain 95% uptime.": ["감염 장비 복구, 보안 직원 채용, 관제실 건설, 가용성 95% 이상.","感染機器を復旧、警備員雇用、SOC建設、稼働率95%。","恢复感染设备、雇用安全员工、建设SOC、可用性95%。"],
 "Build an office, online GPU and liquid cooling; research compute and cooling L1; deliver AI training for 5 profitable days.": ["사무실·연결된 GPU·수랭 설비, 컴퓨팅·냉각 L1, AI 학습 사업 5일 연속 흑자.","事務室・接続GPU・液冷、計算と冷却L1、AI学習事業5日連続黒字。","办公室、联网GPU、液冷、计算与冷却L1、AI训练业务连续盈利5天。"],
 "Reach champion status, build a SOC, hire 3 staff, operate 2 equipped regions and earn 7 consecutive profitable cloud days.": ["챔피언 달성, 관제실·직원 3명, 장비 갖춘 해외 시설 2곳, 클라우드 7일 연속 흑자.","チャンピオン達成、SOC・従業員3名、設備のある海外拠点2つ、クラウド7日連続黒字。","达成冠军、SOC与3名员工、2个配备设备的区域、云业务连续盈利7天。"],
 "%d clients · Ops skill %d · Stable %d/3": ["고객 %d · 운영 능력 %d · 안정 %d/3","顧客 %d・運用技能 %d・安定 %d/3","客户 %d · 运维技能 %d · 稳定 %d/3"],
 "%d/3400 RPS · Stable %d/4": ["%d/3400 RPS · 안정 %d/4","%d/3400 RPS・安定 %d/4","%d/3400 RPS · 稳定 %d/4"],
 "Outage %d/2 · Stable %d/3": ["정전 %d/2 · 안정 %d/3","停電 %d/2・安定 %d/3","停电 %d/2 · 稳定 %d/3"],
 "Infected %d · Security %d · SOC %d/1": ["감염 %d · 보안 %d · 관제실 %d/1","感染 %d・警備 %d・SOC %d/1","感染 %d · 安全 %d · SOC %d/1"],
 "Compute L%d · Cooling L%d · GPU %d · AI days %d/5": ["컴퓨팅 L%d · 냉각 L%d · GPU %d · AI 흑자 %d/5","計算 L%d・冷却 L%d・GPU %d・AI黒字 %d/5","计算 L%d · 冷却 L%d · GPU %d · AI盈利 %d/5"],
 "Equipped regions %d/2 · Staff %d/3 · Cloud days %d/7": ["장비 설치 지역 %d/2 · 직원 %d/3 · 클라우드 흑자 %d/7","設備拠点 %d/2・従業員 %d/3・クラウド黒字 %d/7","配备设备的区域 %d/2 · 员工 %d/3 · 云盈利 %d/7"],
 "Incident active · Backup systems operating": ["장애 진행 중 · 비상 설비 가동","障害発生中・非常設備稼働","事件进行中 · 备用系统运行"],
 "OPERATIONS": ["운영 상태","運用状況","运行状态"],
 "Systems stable · Ready for the next day": ["정상 운영 · 다음 날 진행 가능","正常運用・次の日へ","运行正常 · 可进入下一天"],
 "Company insolvent · Load a save": ["자금 부족 · 저장 불러오기","資金不足・セーブをロード","资金不足 · 读取存档"],
 "Security emergency · Isolate and recover": ["보안 비상 · 격리 및 복구","セキュリティ緊急・隔離と復旧","安全紧急 · 隔离并恢复"],
 "Power bottleneck · Add backup generation": ["전력 병목 · 발전기 증설","電力不足・発電機を追加","电力瓶颈 · 增加发电机"],
 "Cooling bottleneck · Expand cooling": ["냉각 병목 · 냉각 증설","冷却不足・冷却設備を追加","冷却瓶颈 · 扩充冷却"],
 "Capacity bottleneck · Add connected racks": ["용량 병목 · 연결 장비 증설","容量不足・接続設備を追加","容量瓶颈 · 增加连接设备"],
 "Customer opportunity · Review in Overview": ["고객 제안 · 운영 개요 확인","顧客案件・概要を確認","客户机会 · 查看概览"],
 "Research underway · Check the lab": ["연구 진행 중 · 연구실 확인","研究中・ラボを確認","研究中 · 查看实验室"],
 "Customer opportunities": ["고객 특별 제안","顧客特別案件","客户特别机会"],
 "Accept opportunity": ["제안 수락","案件を受諾","接受机会"],
 "Decline": ["거절","辞退","拒绝"],
 "No active opportunity": ["현재 제안 없음","現在の案件なし","暂无机会"],
 "Completed: %d · Next offer day %d": ["완료 %d건 · 다음 제안 %d일","完了 %d件・次回 %d日","完成 %d 项 · 下次第 %d 天"],
 "%d RPS · %.0f%% uptime · %d days · Bonus $%d": ["%d RPS · 가용성 %.0f%% · %d일 · 보너스 $%d","%d RPS・稼働率 %.0f%%・%d日・報酬 $%d","%d RPS · 可用性 %.0f%% · %d天 · 奖励 $%d"],
 "Launch day hosting": ["출시일 호스팅","発売日ホスティング","上线日托管"],
 "Retail weekend": ["주말 쇼핑 행사","週末セール","周末促销"],
 "AI research sprint": ["AI 연구 단기 계약","AI研究短期契約","AI研究短期合同"],
 "A local studio needs extra hosting capacity for its launch.": ["지역 스튜디오가 출시일 호스팅을 요청합니다.","地元スタジオが発売日に容量を必要としています。","本地工作室上线需要额外托管容量。"],
 "A retailer asks for guaranteed service through a busy weekend.": ["쇼핑몰이 바쁜 주말의 안정적 서비스를 요청합니다.","小売業者が週末の安定運用を求めています。","零售商要求周末稳定服务。"],
 "A research team needs dependable GPU infrastructure.": ["연구팀이 안정적인 GPU 인프라를 요청합니다.","研究チームが安定したGPU基盤を求めています。","研究团队需要可靠的GPU基础设施。"],
 "Opportunity completed": ["제안 성공","案件成功","机会完成"],
 "Opportunity missed": ["제안 실패","案件失敗","机会失败"],
 "Opportunity withdrawn": ["제안 철회","案件撤回","机会撤回"],
 "Cost $%d · Upkeep $%d/day\nPower %d W": ["가격 $%d · 유지비 $%d/일\n전력 %d W","価格 $%d・維持費 $%d/日\n電力 %d W","价格 $%d · 维护 $%d/日\n功率 %d W"],
 "Connect to the network to increase service capacity.": ["네트워크에 연결해 처리량을 늘립니다.","ネットワーク接続で容量を増やします。","连接网络以提升容量。"],
 "Supplies AI training, inference and GPU rental.": ["AI 학습·추론·GPU 임대에 사용합니다.","AI学習・推論・GPUレンタルに使用します。","用于AI训练、推理和GPU租赁。"],
 "Supplies object storage capacity.": ["오브젝트 스토리지 용량을 제공합니다.","オブジェクトストレージ容量を提供します。","提供对象存储容量。"],
 "Reduces heat-related capacity loss.": ["발열로 인한 용량 손실을 줄입니다.","熱による容量低下を抑えます。","减少过热容量损失。"],
 "Supports service during power failures.": ["정전 시 서비스 운영을 지원합니다.","停電時のサービスを支えます。","停电时支持服务。"],
 "Improves security or incident recovery.": ["보안 및 장애 복구 능력을 강화합니다.","セキュリティと障害復旧を強化します。","增强安全或故障恢复。"],
 "Connect to the network to support service delivery.": ["네트워크에 연결해 서비스 운영을 지원합니다.","ネットワーク接続でサービスを支えます。","连接网络以支持服务。"],
 "Lifetime cloud profit $%d · Milestones %d/4": ["누적 클라우드 순익 $%d · 업적 %d/4","累計クラウド純利益 $%d · 実績 %d/4","累计云净利 $%d · 成就 %d/4"],
 "Net cloud profit": ["클라우드 순이익","クラウド純利益","云业务净利"],
 "Service SLA": ["서비스 SLA","サービスSLA","服务SLA"],
 "Market share": ["시장 점유율","市場シェア","市场份额"],
 "Regional RPS": ["지역 처리량","地域RPS","区域RPS"],
 "Business": ["사업","事業","业务"],
 "Regions": ["지역","地域","区域"],
 "Market": ["시장","市場","市场"],
 "People": ["인사","人員","人员"],
 "Market competition": ["시장 경쟁","市場競争","市场竞争"],
 "Your company": ["우리 회사","自社","本公司"],
 "GPU online %d · Fatigue %.0f%% · Morale %.0f%%": ["GPU %d · 피로 %.0f%% · 사기 %.0f%%","GPU %d · 疲労 %.0f%% · 士気 %.0f%%","GPU %d · 疲劳 %.0f%% · 士气 %.0f%%"],
 "%.1f%% share · $%d/day profit": ["점유율 %.1f%% · 일 순익 $%d","シェア %.1f%% · 日利益 $%d","份额 %.1f%% · 日利润 $%d"],
 "%.1f%% · %d RPS · $%.2f price": ["%.1f%% · %d RPS · 가격 $%.2f","%.1f%% · %d RPS · 価格 $%.2f","%.1f%% · %d RPS · 价格 $%.2f"],
 "%d units · $%d base · SLA %.0f%%": ["%d 단위 · 기본 $%d · SLA %.0f%%","%d単位 · 基本 $%d · SLA %.0f%%","%d 单位 · 基础 $%d · SLA %.0f%%"],
 "Served %d/%d · $%d · %.0f%%": ["처리 %d/%d · $%d · %.0f%%","処理 %d/%d · $%d · %.0f%%","已处理 %d/%d · $%d · %.0f%%"],
 "Not built": ["미건설","未建設","未建造"],
 "Lv.%d · %d RPS · %d/%d slots": ["Lv.%d · %d RPS · %d/%d 슬롯","Lv.%d · %d RPS · %d/%d スロット","Lv.%d · %d RPS · %d/%d 插槽"],
 "Maximum level": ["최대 레벨","最大レベル","最高等级"],
 "Expand facility": ["시설 확장","施設拡張","扩建设施"],
 "Regional equipment": ["지역 장비","地域設備","区域设备"],
 "Click installed equipment to sell for 60% of purchase price.": ["설치 장비를 클릭하면 구매가의 60%에 판매됩니다.","設置設備をクリックすると購入価格の60%で売却します。","点击已安装设备，以购买价的60%出售。"],
 "Cost $%d · Upkeep $%d/day\nPower %d W · Heat %d W": ["가격 $%d · 유지비 $%d/일\n전력 %d W · 발열 %d W","価格 $%d · 維持費 $%d/日\n電力 %d W · 発熱 %d W","价格 $%d · 维护费 $%d/日\n电力 %d W · 热量 %d W"],
 "Regional equipment updated.": ["지역 장비 변경 완료","地域設備を更新しました。","区域设备已更新。"],
 "Cannot build or sell here.": ["이 위치에 설치하거나 판매할 수 없습니다.","ここでは設置または売却できません。","无法在此建造或出售。"],
 "Select equipment, then click a floor tile.": ["장비를 선택한 뒤 바닥 타일을 클릭하세요.","設備を選んで床タイルをクリックしてください。","选择设备后点击地板格。"],
 "Fire suppression": ["소화 설비","消火設備","消防灭火设备"],
 "Regional floor plan": ["지역별 건설 맵","地域別フロア","区域建设布局"],
 "Regional RPS %d · Cash $%d\nPower %d / %d W · Cooling %d / %d W": ["지역 RPS %d · 자금 $%d\n전력 %d / %d W · 냉각 %d / %d W","地域 RPS %d · 資金 $%d\n電力 %d / %d W · 冷却 %d / %d W","区域 RPS %d · 资金 $%d\n电力 %d / %d W · 冷却 %d / %d W"],
 "Empty slot": ["빈 공간","空きスロット","空闲位置"],
 "Promote": ["승진","昇進","晋升"],
 "Facility fire": ["시설 화재","施設火災","设施火灾"],
 "Insider breach": ["내부자 정보 유출","内部情報漏洩","内部人员泄露"],
 "Enterprise": ["기업 경영","企業経営","企业经营"],
 "AI": ["AI","AI","AI"],
 "GPU rack": ["GPU 랙","GPUラック","GPU机架"],
 "Liquid cooling": ["수랭 냉각","液冷","液冷"],
 "Storage array": ["스토리지 어레이","ストレージアレイ","存储阵列"],
 "Liquid": ["수랭","液冷","液冷"],
 "Storage": ["스토리지","ストレージ","存储"],
 "Cloud and AI products": ["클라우드 및 AI 상품","クラウド・AI商品","云与AI产品"],
 "Virtual machines": ["가상 서버","仮想マシン","虚拟机"],
 "Managed database": ["관리형 DB","マネージドDB","托管数据库"],
 "Object storage": ["오브젝트 스토리지","オブジェクトストレージ","对象存储"],
 "Kubernetes": ["쿠버네티스","Kubernetes","Kubernetes"],
 "AI training": ["AI 학습","AI学習","AI训练"],
 "AI inference": ["AI 추론","AI推論","AI推理"],
 "GPU rental": ["GPU 임대","GPUレンタル","GPU租赁"],
 "Budget": ["저가형","低価格","经济型"],
 "Premium": ["고급형","プレミアム","高级"],
 "Off": ["끄기","オフ","关闭"],
 "Regional capacity": ["지역 시설 용량","地域施設容量","区域容量"],
 "Europe": ["유럽","欧州","欧洲"],
 "Asia Pacific": ["아시아 태평양","アジア太平洋","亚太"],
 "North America": ["북미","北米","北美"],
 "Active-active": ["액티브-액티브","アクティブ・アクティブ","双活"],
 "Disaster recovery": ["재해 복구","災害復旧","灾难恢复"],
 "Network outage": ["네트워크 단절","ネットワーク障害","网络中断"],
 "Cooling failure": ["냉각 장애","冷却障害","冷却故障"],
 "Regional disaster": ["지역 재난","地域災害","区域灾害"],
 "Workforce policies": ["직원 정책","人員方針","人员政策"],
 "Workforce management": ["직원 관리","人員管理","人员管理"],
 "Shift rotation": ["교대 근무","交代勤務","轮班"],
 "Staff benefits": ["직원 복지","福利厚生","员工福利"],
 "Cloud revenue $%d · Costs $%d\nService SLA %.1f%% · Market share %.1f%%\nGPU online %d · Remote RPS %d\nFatigue %.0f%% · Morale %.0f%%": ["클라우드 매출 $%d · 비용 $%d\nSLA %.1f%% · 점유율 %.1f%%\nGPU 온라인 %d · 지역 RPS %d\n피로도 %.0f%% · 만족도 %.0f%%","クラウド売上 $%d · 費用 $%d\nSLA %.1f%% · シェア %.1f%%\nGPU稼働 %d · 地域RPS %d\n疲労 %.0f%% · 士気 %.0f%%","云收入 $%d · 成本 $%d\nSLA %.1f%% · 份额 %.1f%%\n在线GPU %d · 区域RPS %d\n疲劳 %.0f%% · 士气 %.0f%%"],
 "Retry scenario": ["시나리오 재도전","シナリオ再挑戦","重试场景"],
 "Restart this scenario? Unsaved progress will be lost.": ["시나리오를 다시 시작할까요? 저장하지 않은 진행 상황은 사라집니다.","シナリオを再開しますか？未保存の進行状況は失われます。","重新开始场景？未保存的进度将丢失。"],
 "Completed on day %d · Reward $%d": ["%d일 차 완료 · 보상 $%d","%d日目に達成 · 報酬 $%d","第%d天完成 · 奖励 $%d"],
 "Company insolvent": ["회사 자금 고갈","会社資金不足","公司资金耗尽"],
 "Incident target missed": ["장애 대응 목표 미달","障害対応目標未達","未达到事件应对目标"],
 "Deadline reached": ["제한 기한 종료","期限終了","期限已到"],
 "Incoming incident: %s · Day %d": ["예정 장애: %s · %d일 차","予定障害: %s · %d日目","即将发生: %s · 第%d天"],
 "[LOCKED]": ["[잠김]","[ロック]","[锁定]"],
 "Best completion: day %d": ["최고 기록: %d일 차","最速記録: %d日目","最佳记录: 第%d天"],
 "Sandbox / new company": ["샌드박스 / 새 회사","サンドボックス / 新会社","沙盒 / 新公司"],
 "Cancel": ["취소","キャンセル","取消"],
 "%d/2 · %d RPS · %.1f%%": ["%d/2 · %d RPS · %.1f%%","%d/2 · %d RPS · %.1f%%","%d/2 · %d RPS · %.1f%%"],
 "%d clients · %d RPS · %d stable days": ["고객 %d · %d RPS · 안정 %d일","顧客 %d · %d RPS · 安定 %d日","客户 %d · %d RPS · 稳定 %d天"],
 "%d/2 successful incident days": ["장애 대응 성공 %d/2일","障害対応成功 %d/2日","成功应对 %d/2天"],
 "%d infected · %d isolated · %.1f%%": ["감염 %d · 격리 %d · %.1f%%","感染 %d · 隔離 %d · %.1f%%","感染 %d · 隔离 %d · %.1f%%"],
 "Compute L%d · Cooling L%d · %d RPS": ["컴퓨트 L%d · 냉각 L%d · %d RPS","計算 L%d · 冷却 L%d · %d RPS","计算 L%d · 冷却 L%d · %d RPS"],
 "Build a reliable hosting company from a modest startup.": ["작은 창업 회사에서 안정적인 호스팅 기업으로 성장하세요.","小さな会社から信頼できるホスティング企業へ。","从小型初创企业发展为可靠的托管公司。"],
 "Expand to 6×6, sign 2 clients, reach 1000 RPS and 95% uptime.": ["6×6 확장, 고객 2곳, 1000 RPS, 가용성 95% 달성.","6×6に拡張し、顧客2社、1000 RPS、稼働率95%を達成。","扩展至6×6，签约2位客户，达到1000 RPS和95%可用性。"],
 "An online retailer's launch will double demand on day 3.": ["3일 차에 온라인 쇼핑몰 오픈으로 트래픽이 급증합니다.","3日目にオンラインストア開店で需要が急増します。","第3天在线商城开业，需求将激增。"],
 "Reach 1800 RPS, 3 clients and 2 profitable stable days.": ["1800 RPS, 고객 3곳, 수익과 안정 가용성 2일 달성.","1800 RPS、顧客3社、黒字と安定稼働2日を達成。","达到1800 RPS、3位客户及连续2天盈利稳定运行。"],
 "The utility grid fails on day 3. Build backup power before it happens.": ["3일 차에 전력망이 중단됩니다. 사전에 비상 전력을 구축하세요.","3日目に停電します。事前に非常電源を準備してください。","第3天电网停电，提前建设备用电源。"],
 "Install a generator and UPS; keep uptime at 90% for 2 outage days.": ["발전기와 UPS 설치, 정전 중 2일 가용성 90% 유지.","発電機とUPSを設置し、停電中2日間稼働率90%を維持。","安装发电机和UPS，停电期间2天保持90%可用性。"],
 "A ransomware attack arrives on day 3. Contain and recover affected systems.": ["3일 차 랜섬웨어 공격에 대비해 감염을 차단하고 시스템을 복구하세요.","3日目のランサムウェア攻撃に備え、封じ込めと復旧を行う。","第3天遭遇勒索软件攻击，隔离并恢复受影响系统。"],
 "Recover all infected and isolated devices, keep a backup and reach 95% uptime.": ["감염·격리 장비 모두 복구, 백업 유지 및 가용성 95% 달성.","感染・隔離機器をすべて復旧し、バックアップと稼働率95%を確保。","恢复全部感染和隔离设备，保留备份并达到95%可用性。"],
 "Prepare compute and cooling research for demanding new clients.": ["고성능 서비스를 원하는 신규 고객을 위해 컴퓨트·냉각 연구를 준비하세요.","高性能サービスを求める顧客に備え、計算と冷却を研究する。","为高性能服务客户做好计算与冷却研究。"],
 "Research compute and cooling to level 1 and reach 2400 RPS.": ["컴퓨트·냉각 연구 각각 레벨 1, 2400 RPS 달성.","計算と冷却の研究をレベル1にし、2400 RPSを達成。","计算与冷却研究均达到1级，容量达到2400 RPS。"],
 "Scale the campus into a profitable regional cloud provider.": ["캠퍼스를 확장해 수익성 있는 대형 클라우드 기업으로 성장하세요.","施設を拡大し、黒字の大規模クラウド事業者へ。","扩大园区，成为盈利的大型云服务商。"],
 "Reach 4 clients, 3200 RPS, 80 reputation and 5 profitable stable days.": ["고객 4곳, 3200 RPS, 평판 80, 수익·안정 운영 5일 달성.","顧客4社、3200 RPS、評判80、黒字と安定稼働5日を達成。","达到4位客户、3200 RPS、80声誉及连续5天盈利稳定运行。"],
 "Grow a business on a tight budget.": ["제한된 예산으로 회사를 성장시키세요.","限られた予算で事業を成長させる。","在紧张预算下发展企业。"],
 "Sign 2 clients and reach 1000 RPS with positive cash and 95% uptime.": ["고객 2곳, 1000 RPS, 양의 보유 자금, 가용성 95% 달성.","顧客2社、1000 RPS、資金プラス、稼働率95%を達成。","签约2位客户，达到1000 RPS、正现金及95%可用性。"],
 "Keep clients happy under a time limit.": ["제한 시간 내 고객 서비스 품질을 안정화하세요.","制限時間内にサービス品質を安定させる。","在期限内保持客户服务质量。"],
 "Reach 3 clients and 5 profitable stable days at 99% uptime.": ["고객 3곳, 수익과 99% 가용성 5일 연속 유지.","顧客3社、黒字と稼働率99%を5日間維持。","达到3位客户，连续5天盈利且可用性99%。"],
 "A three-day blackout starts on day 2.": ["2일 차부터 3일간 정전이 발생합니다.","2日目から3日間停電します。","第2天开始持续3天的停电。"],
 "A sustained DDoS attack starts on day 2.": ["2일 차부터 지속적인 DDoS 공격이 시작됩니다.","2日目から持続的なDDoS攻撃が始まります。","第2天开始持续DDoS攻击。"],
 "Connect DDoS protection and keep uptime at 85% for 2 attack days.": ["DDoS 방어 장비 연결, 공격 중 2일 가용성 85% 유지.","DDoS対策機器を接続し、攻撃中2日間稼働率85%を維持。","连接DDoS防护设备，攻击期间2天保持85%可用性。"],
 "Ransomware starts on day 2. Restore every compromised device.": ["2일 차 랜섬웨어 공격 발생. 모든 감염 장비를 복구하세요.","2日目にランサムウェア攻撃。感染機器をすべて復旧する。","第2天遭遇勒索软件攻击，恢复所有受损设备。"],
 "Start with a regional facility and keep managing without a deadline.": ["중형 데이터센터에서 시작해 기한 없이 계속 운영하세요.","中規模施設から始め、期限なく運営を続ける。","从中型设施开始，无期限持续经营。"],
 "Grow at your own pace; normal economics and random incidents remain.": ["자유롭게 성장하세요. 기존 경제와 무작위 장애는 유지됩니다.","自分のペースで成長。通常の経済とランダム障害は継続。","按自己的节奏发展，正常经济与随机事件保留。"],
 "Campaign and scenarios": ["캠페인 및 시나리오","キャンペーンとシナリオ","战役和场景"],
 "Campaign": ["캠페인","キャンペーン","战役"],
 "Challenge": ["챌린지","チャレンジ","挑战"],
 "Disaster response": ["재난 대응","災害対応","灾难响应"],
 "Endless": ["무한 경영","無限経営","无尽经营"],
 "Scenario objectives": ["시나리오 목표","シナリオ目標","场景目标"],
 "Choose another scenario": ["다른 시나리오 선택","別のシナリオを選ぶ","选择其他场景"],
 "Start scenario": ["시나리오 시작","シナリオ開始","开始场景"],
 "No deadline": ["기한 없음","期限なし","无期限"],
 "Day %d / %d": ["%d일 / %d일","%d日 / %d日","第%d天 / %d天"],
 "Scenario complete!": ["시나리오 완료!","シナリオ達成！","场景完成！"],
 "Scenario failed.": ["시나리오 실패","シナリオ失敗","场景失败"],
 "Scenario started.": ["시나리오 시작","シナリオ開始","场景开始"],
 "Start a new company in the selected save slot.": ["선택한 저장 슬롯에 새 회사를 시작합니다.","選択したスロットで新しい会社を始めます。","在选定存档槽中创建新公司。"],
 "Complete the previous chapter to unlock.": ["이전 챕터를 완료하면 해금됩니다.","前の章をクリアすると解放されます。","完成上一章后解锁。"],
 "01 · Garage startup": ["01 · 차고에서 시작된 회사","01 · ガレージ起業","01 · 车库创业"],
 "02 · Traffic explosion": ["02 · 폭발적인 트래픽","02 · トラフィック急増","02 · 流量激增"],
 "03 · Blackout": ["03 · 블랙아웃","03 · 大停電","03 · 大停电"],
 "04 · Ransomware attack": ["04 · 랜섬웨어의 습격","04 · ランサムウェア攻撃","04 · 勒索软件攻击"],
 "05 · AI era": ["05 · AI 시대의 개막","05 · AI時代","05 · AI时代"],
 "06 · Global cloud empire": ["06 · 글로벌 클라우드 제국","06 · グローバルクラウド帝国","06 · 全球云帝国"],
 "Lean startup": ["알뜰한 창업","低予算の起業","精益创业"],
 "High availability sprint": ["고가용성 스프린트","高可用性スプリント","高可用性冲刺"],
 "Emergency power": ["비상 전력","非常電源","应急电力"],
 "Under siege": ["DDoS 포위","DDoS包囲","DDoS围攻"],
 "Recovery room": ["복구 작전","復旧作戦","恢复行动"],
 "Open-ended expansion": ["끝없는 확장","無限の拡張","无限扩张"],
 "DATA CENTER TYCOON": [
  "데이터센터 타이쿤",
  "データセンタータイクーン",
  "数据中心大亨"
 ],
 "BUILD  •  MANAGE  •  GROW": [
  "건설 · 운영 · 성장",
  "建設・運営・成長",
  "建设 · 运营 · 成长"
 ],
 "START": [
  "시작",
  "開始",
  "开始"
 ],
 "PAUSE": [
  "일시정지",
  "一時停止",
  "暂停"
 ],
 "NEXT DAY": [
  "다음 날",
  "翌日",
  "下一天"
 ],
 "SAVE": [
  "저장",
  "保存",
  "保存"
 ],
 "LOAD": [
  "불러오기",
  "読込",
  "读取"
 ],
 "MENU": [
  "메뉴",
  "メニュー",
  "菜单"
 ],
 "%dx SPEED": [
  "%d배속",
  "%d倍速",
  "%d倍速"
 ],
 "DAY": [
  "일차",
  "日数",
  "天数"
 ],
 "CASH": [
  "보유 자금",
  "資金",
  "资金"
 ],
 "DAILY PROFIT": [
  "일일 수익",
  "日次利益",
  "每日利润"
 ],
 "TRAFFIC": [
  "트래픽",
  "通信量",
  "流量"
 ],
 "AVAILABILITY": [
  "가용성",
  "稼働率",
  "可用性"
 ],
 "REPUTATION": [
  "평판",
  "評判",
  "声誉"
 ],
 "Facility": [
  "시설",
  "施設",
  "设施"
 ],
 "MOVE": [
  "이동",
  "移動",
  "移动"
 ],
 "CABLE": [
  "연결",
  "配線",
  "连线"
 ],
 "HEAT": [
  "온도",
  "温度",
  "温度"
 ],
 "ISOLATE": [
  "격리",
  "隔離",
  "隔离"
 ],
 "EXPAND $3500": [
  "확장 $3500",
  "拡張 $3500",
  "扩建 $3500"
 ],
 "RESET VIEW": [
  "시점 초기화",
  "視点リセット",
  "重置视角"
 ],
 "Clients": [
  "고객",
  "顧客",
  "客户"
 ],
 "SOC": [
  "관제",
  "監視",
  "监控"
 ],
 "Team": [
  "직원",
  "社員",
  "员工"
 ],
 "Lab": [
  "연구",
  "研究",
  "研究"
 ],
 "Goals": [
  "목표",
  "目標",
  "目标"
 ],
 "Rooms": [
  "공간",
  "部屋",
  "区域"
 ],
 "Client contracts": [
  "고객 계약",
  "顧客契約",
  "客户合同"
 ],
 "Grow reputation to unlock clients.": [
  "평판을 높여 신규 고객을 해금하세요.",
  "評判を上げて顧客を解放。",
  "提高声誉解锁客户。"
 ],
 "Equipment workshop": [
  "장비 상점",
  "機器ショップ",
  "设备商店"
 ],
 "Core": [
  "기본",
  "基本",
  "基础"
 ],
 "Security": [
  "보안",
  "セキュリティ",
  "安全"
 ],
 "Utilities": [
  "설비",
  "設備",
  "设施"
 ],
 "Company journal": [
  "운영 일지",
  "運営日誌",
  "运营日志"
 ],
 "Your crew": [
  "직원 관리",
  "社員管理",
  "员工管理"
 ],
 "Hire employee  $600": [
  "직원 채용 $600",
  "社員雇用 $600",
  "雇用员工 $600"
 ],
 "Auto response: ON": [
  "자동 대응: 켜짐",
  "自動対応：オン",
  "自动响应：开"
 ],
 "Auto response: OFF": [
  "자동 대응: 꺼짐",
  "自動対応：オフ",
  "自动响应：关"
 ],
 "Maintenance  $250": [
  "유지보수 $250",
  "保守 $250",
  "维护 $250"
 ],
 "Fire": [
  "해고",
  "解雇",
  "解雇"
 ],
 "Operations": [
  "운영",
  "運営",
  "运营"
 ],
 "Research": [
  "연구",
  "研究",
  "研究"
 ],
 "Technology lab": [
  "기술 연구소",
  "技術研究所",
  "技术实验室"
 ],
 "No active project": [
  "진행 중인 연구 없음",
  "研究なし",
  "没有进行中的研究"
 ],
 "Research skill: %d": [
  "연구 능력: %d",
  "研究能力：%d",
  "研究能力：%d"
 ],
 "Compute": [
  "+ 컴퓨팅",
  "演算",
  "计算"
 ],
 "Efficiency": [
  "전력 효율",
  "電力効率",
  "电力效率"
 ],
 "Cooling": [
  "냉각",
  "冷却",
  "冷却"
 ],
 "+20% compute / level": [
  "단계당 처리 성능 +20%",
  "レベルごと演算 +20%",
  "每级算力 +20%"
 ],
 "-8% power / level": [
  "단계당 소비 전력 -8%",
  "レベルごと電力 -8%",
  "每级电耗 -8%"
 ],
 "+15% cooling / level": [
  "단계당 냉각 능력 +15%",
  "レベルごと冷却 +15%",
  "每级冷却 +15%"
 ],
 "Assign staff to Research. Projects finish over game days; one project at a time.": [
  "연구원을 배정하세요. 연구는 게임 일수에 따라 한 번에 하나씩 진행됩니다。",
  "研究員を配置。研究は一度に一件、日数で進行。",
  "分配研究员。每天推进研究，一次一个项目。"
 ],
 "Security operations": [
  "보안 관제",
  "セキュリティ監視",
  "安全运营"
 ],
 "Isolate device": [
  "장비 격리",
  "機器隔離",
  "隔离设备"
 ],
 "Mitigate traffic": [
  "트래픽 완화",
  "通信緩和",
  "缓解流量"
 ],
 "Contain threat": [
  "위협 억제",
  "脅威封じ込め",
  "遏制威胁"
 ],
 "Restore devices": [
  "장비 복구",
  "機器復旧",
  "恢复设备"
 ],
 "One paid response per day. Isolate infected devices, then restore. Research improves defense.": [
  "하루 한 번 유료 대응 가능. 감염 장비를 격리한 뒤 복구하세요.",
  "有料対応は1日1回。感染機器を隔離して復旧。",
  "每天一次付费响应。先隔离感染设备再恢复。"
 ],
 "YOUR CLOUD. YOUR COMPANY.": [
  "나만의 클라우드, 나만의 회사",
  "自分のクラウド、自分の会社",
  "你的云，你的公司"
 ],
 "From one rack to a thriving digital empire.": [
  "작은 서버 랙에서 거대한 디지털 기업으로.",
  "一台のラックから巨大デジタル企業へ。",
  "从一台机架到数字帝国。"
 ],
 "DESIGN  •  OPERATE  •  DEFEND  •  EXPAND": [
  "설계 · 운영 · 방어 · 확장",
  "設計・運営・防衛・拡張",
  "设计 · 运营 · 防御 · 扩建"
 ],
 "Build a tiny data center. Grow a big dream.": [
  "작은 데이터센터에서 큰 꿈을 키우세요.",
  "小さな施設から大きな夢へ。",
  "小小数据中心，大大梦想。"
 ],
 "Continue current company": [
  "현재 회사 계속하기",
  "現在の会社を続ける",
  "继续当前公司"
 ],
 "New company": [
  "새 회사",
  "新しい会社",
  "新建公司"
 ],
 "Load saved company": [
  "수동 저장 불러오기",
  "手動保存を読込",
  "读取手动存档"
 ],
 "Load autosave": [
  "자동 저장 불러오기",
  "自動保存を読込",
  "读取自动存档"
 ],
 "Exit game": [
  "게임 종료",
  "ゲーム終了",
  "退出游戏"
 ],
 "Music: ON": [
  "음악: 켜짐",
  "音楽：オン",
  "音乐：开"
 ],
 "Music: OFF": [
  "음악: 꺼짐",
  "音楽：オフ",
  "音乐：关"
 ],
 "Effects: ON": [
  "효과음: 켜짐",
  "効果音：オン",
  "音效：开"
 ],
 "Effects: OFF": [
  "효과음: 꺼짐",
  "効果音：オフ",
  "音效：关"
 ],
 "Autosave: ON": [
  "자동 저장: 켜짐",
  "自動保存：オン",
  "自动保存：开"
 ],
 "Autosave: OFF": [
  "자동 저장: 꺼짐",
  "自動保存：オフ",
  "自动保存：关"
 ],
 "Growth missions": [
  "성장 미션",
  "成長ミッション",
  "成长任务"
 ],
 "Claim": [
  "보상 받기",
  "報酬受取",
  "领取"
 ],
 "Claimed": [
  "완료",
  "受取済",
  "已领取"
 ],
 "In progress": [
  "진행 중",
  "進行中",
  "进行中"
 ],
 "First expansion": [
  "첫 확장",
  "初の拡張",
  "首次扩建"
 ],
 "Expand the facility to 6 × 6": [
  "시설을 6×6으로 확장",
  "施設を6×6に拡張",
  "扩建至6×6"
 ],
 "Growing business": [
  "사업 성장",
  "事業成長",
  "业务增长"
 ],
 "Sign a second client": [
  "두 번째 고객 계약",
  "顧客を2社に",
  "签约第二位客户"
 ],
 "Build your team": [
  "팀 구성",
  "チーム結成",
  "组建团队"
 ],
 "Hire three employees": [
  "직원 3명 채용",
  "社員3人を雇用",
  "雇用3名员工"
 ],
 "Connected capacity": [
  "네트워크 성장",
  "接続容量",
  "连接容量"
 ],
 "Reach 1100 RPS network capacity": [
  "네트워크 1100 RPS 달성",
  "1100 RPSを達成",
  "网络达到1100 RPS"
 ],
 "Innovation": [
  "기술 혁신",
  "技術革新",
  "技术创新"
 ],
 "Complete any technology research": [
  "기술 연구 1개 완료",
  "技術研究を1件完了",
  "完成任一技术研究"
 ],
 "Regional hub": [
  "지역 거점",
  "地域拠点",
  "区域枢纽"
 ],
 "Expand the facility to 9 × 9": [
  "시설을 9×9로 확장",
  "施設を9×9に拡張",
  "扩建至9×9"
 ],
 "Trusted provider": [
  "신뢰받는 기업",
  "信頼される企業",
  "可信服务商"
 ],
 "Reach 75 reputation": [
  "평판 75 달성",
  "評判75を達成",
  "声誉达到75"
 ],
 "Tutorial": [
  "튜토리얼",
  "チュートリアル",
  "教程"
 ],
 "Skip": [
  "건너뛰기",
  "スキップ",
  "跳过"
 ],
 "Replay": [
  "다시 보기",
  "再開",
  "重玩"
 ],
 "Tutorial complete!": [
  "튜토리얼 완료!",
  "チュートリアル完了！",
  "教程完成！"
 ],
 "Advance one day with NEXT DAY.": [
  "다음 날 버튼으로 하루 진행하세요.",
  "翌日ボタンで1日進める。",
  "点击下一天推进一天。"
 ],
 "Buy a second Server and place it on a free tile.": [
  "서버를 추가 구매해 빈 타일에 설치하세요.",
  "サーバーを購入し空きタイルに設置。",
  "购买第二台服务器并放在空格。"
 ],
 "Use CABLE to connect the new Server to your uplink.": [
  "연결 버튼으로 새 서버와 네트워크 장비를 연결하세요.",
  "配線で新サーバーと回線機器を接続。",
  "用连线连接新服务器和上联。"
 ],
 "Open Clients and sign a second contract.": [
  "고객 메뉴에서 두 번째 계약을 체결하세요.",
  "顧客タブで2件目を契約。",
  "在客户页签约第二位客户。"
 ],
 "Open Team and hire an employee.": [
  "직원 메뉴에서 직원 한 명을 채용하세요.",
  "社員タブで1人雇用。",
  "在员工页雇用一人。"
 ],
 "Use EXPAND to grow the facility.": [
  "확장 버튼으로 시설을 넓히세요.",
  "拡張ボタンで施設を広げる。",
  "点击扩建扩大设施。"
 ],
 "Room planning": [
  "공간 설계",
  "部屋の設計",
  "区域规划"
 ],
 "Server": [
  "서버",
  "サーバー",
  "服务器"
 ],
 "Office": [
  "사무실",
  "オフィス",
  "办公室"
 ],
 "Break": [
  "휴게실",
  "休憩室",
  "休息室"
 ],
 "Three empty tiles in a zone grant a staff bonus. Click a room type, then paint tiles.": [
  "구역의 빈 타일 3개마다 직원 보너스 조건을 충족합니다. 공간 종류를 선택한 뒤 타일을 클릭하세요.",
  "同じ区域の空きタイル3枚で社員ボーナス。種類を選びタイルをクリック。",
  "同一区域3个空格可获得员工加成。选择区域类型并点击格子。"
 ],
 "Click a tile to designate a room zone.": [
  "타일을 클릭해 공간을 지정하세요.",
  "タイルをクリックして区域を指定。",
  "点击格子指定区域。"
 ],
 "Zone designated. Three empty tiles give a staff bonus.": [
  "공간 지정 완료. 빈 타일 3개로 직원 보너스를 얻으세요.",
  "区域指定完了。空き3枚でボーナス。",
  "区域已指定，3个空格获得加成。"
 ],
 "Database": [
  "DB",
  "DB",
  "数据库"
 ],
 "Cache": [
  "캐시",
  "キャッシュ",
  "缓存"
 ],
 "Network": [
  "네트워크",
  "回線",
  "网络"
 ],
 "Firewall": [
  "방화벽",
  "ファイアウォール",
  "防火墙"
 ],
 "DDoS guard": [
  "DDoS 방어",
  "DDoS防御",
  "DDoS防护"
 ],
 "Backup": [
  "백업",
  "バックアップ",
  "备份"
 ],
 "Engineer": [
  "엔지니어",
  "技術者",
  "工程师"
 ],
 "Router": [
  "라우터",
  "ルーター",
  "路由器"
 ],
 "Switch": [
  "스위치",
  "スイッチ",
  "交换机"
 ],
 "Balancer": [
  "분산기",
  "負荷分散",
  "负载均衡"
 ],
 "Generator": [
  "발전기",
  "発電機",
  "发电机"
 ],
 "Cooler": [
  "냉각기",
  "冷却機",
  "冷却器"
 ],
 "Local web hosting": [
  "지역 웹 호스팅",
  "地域ホスティング",
  "本地托管"
 ],
 "Online retailer": [
  "온라인 쇼핑몰",
  "通販企業",
  "在线零售商"
 ],
 "Game studio": [
  "게임 스튜디오",
  "ゲーム会社",
  "游戏工作室"
 ],
 "Digital bank": [
  "디지털 은행",
  "デジタル銀行",
  "数字银行"
 ],
 "Global cloud": [
  "글로벌 클라우드",
  "世界クラウド",
  "全球云"
 ],
 "None": [
  "없음",
  "なし",
  "无"
 ],
 "Data breach": [
  "정보 유출",
  "情報漏洩",
  "数据泄露"
 ],
 "Ransomware": [
  "랜섬웨어",
  "ランサムウェア",
  "勒索软件"
 ],
 "Hardware failure": [
  "장비 장애",
  "機器故障",
  "硬件故障"
 ],
 "Traffic surge": [
  "트래픽 급증",
  "通信急増",
  "流量激增"
 ],
 "Power outage": [
  "정전",
  "停電",
  "停电"
 ],
 "Select equipment, then click an empty tile.": [
  "장비 선택 후 빈 타일을 클릭하세요.",
  "機器を選び空きタイルをクリック。",
  "选择设备后点击空格。"
 ],
 "Choose the second device.": [
  "두 번째 장비를 선택하세요.",
  "2台目を選択。",
  "选择第二台设备。"
 ],
 "Game saved.": [
  "게임 저장 완료.",
  "保存完了。",
  "游戏已保存。"
 ],
 "Game loaded.": [
  "게임 불러오기 완료.",
  "読込完了。",
  "游戏已读取。"
 ],
 "Capacity %d RPS  |  Upkeep $%d/day  |  Incident: %s": [
  "처리량 %d RPS | 유지비 $%d/일 | 장애: %s",
  "容量 %d RPS | 維持費 $%d/日 | 障害: %s",
  "容量 %d RPS | 维护费 $%d/天 | 事件: %s"
 ],
 "Power %.1f / %.1f kW  |  Cooling %.1f / %.1f kW  |  %.1f °C  |  %d cables": [
  "전력 %.1f / %.1f kW | 냉각 %.1f / %.1f kW | %.1f °C | 연결 %d",
  "電力 %.1f / %.1f kW | 冷却 %.1f / %.1f kW | %.1f °C | 配線 %d",
  "电力 %.1f / %.1f kW | 冷却 %.1f / %.1f kW | %.1f °C | 连线 %d"
 ],
 "%d / %d crew  |  Payroll $%d/day\nFacility wear %.1f%%": [
  "직원 %d / %d명 | 급여 $%d/일\n시설 노후도 %.1f%%",
  "社員 %d / %d | 給与 $%d/日\n老朽度 %.1f%%",
  "员工 %d / %d | 工资 $%d/天\n设施磨损 %.1f%%"
 ],
 "%s | Threat %d/5\nDetection %d%% | %d infected\n%d isolated | %d days remaining": [
  "%s | 위험 %d/5\n탐지 %d%% | 감염 %d\n격리 %d | 남은 %d일",
  "%s | 脅威 %d/5\n検知 %d%% | 感染 %d\n隔離 %d | 残り%d日",
  "%s | 威胁 %d/5\n检测 %d%% | 感染 %d\n隔离 %d | 剩余%d天"
 ],
"[ACTIVE]": ["[계약 중]","[契約中]","[已签约]"],
"[SIGN]": ["[계약]","[契約]","[签约]"],
"[REP %d]": ["[평판 %d]","[評判 %d]","[声誉 %d]"],
"%s  %s\n%d RPS  /  $%d daily": ["%s %s\n%d RPS / $%d/일","%s %s\n%d RPS / $%d/日","%s %s\n%d RPS / $%d/天"],
"Check power and cooling!": ["전력과 냉각을 확인하세요!","電力と冷却を確認！","检查电力和冷却！"],
"Connect devices with CABLE.": ["장비를 연결하세요.","機器を配線で接続。","请连接设备。"],
"Uh-oh! Check the affected equipment.": ["장애 장비를 확인하세요!","障害機器を確認！","检查故障设备！"],
"Great work! Your clients are happy.": ["잘했어요! 고객이 만족하고 있어요.","順調です！顧客は満足。","干得好！客户很满意。"],
"Let’s add more capacity!": ["처리 용량을 늘려 보세요!","容量を増やしましょう！","增加处理容量吧！"],
"INSOLVENT  /  Start a new company or load a save.": ["파산 / 새 게임을 시작하거나 저장 파일을 불러오세요.","資金不足 / 新規開始または保存を読込。","破产 / 新建公司或读取存档。"],
"Cable mode: click two network devices. Click an existing pair to remove.": ["장비 두 개를 클릭해 연결하거나 기존 연결을 제거하세요.","機器2台を選択して配線または解除。","点击两台设备连接或移除连线。"],
"Click equipment, then an empty tile to relocate it.": ["장비를 클릭하고 이동할 빈 타일을 선택하세요.","機器を選択して空きタイルへ移動。","选择设备，再点击空格移动。"],
"Isolation mode: click a network device to quarantine or reconnect.": ["네트워크 장비를 클릭해 격리하거나 연결을 복원하세요.","機器を選択して隔離または再接続。","点击网络设备隔离或重新连接。"],
"Installed! Place another or right-click to cancel.": ["설치 완료! 계속 설치하거나 우클릭해 취소하세요.","設置完了！続けるか右クリックで取消。","安装成功！继续放置或右键取消。"],
"Facility expanded. More floor tiles are available.": ["시설 확장 완료! 새 타일을 이용하세요.","施設拡張完了！新しいタイルが利用可能。","设施已扩建！可使用新格子。"],
"Cable updated. Select another pair.": ["연결 변경 완료. 다음 장비를 선택하세요.","配線更新完了。次の機器を選択。","连线已更新，选择下一组。"],
"Equipment relocated. Select another rack.": ["장비 이동 완료. 다음 장비를 선택하세요.","移動完了。次の機器を選択。","设备已移动，选择下一台。"],
"Choose the destination tile.": ["이동할 타일을 선택하세요.","移動先を選択。","选择目标格子。"],
"Place %s on a free tile.": ["빈 타일에 %s 설치","空きタイルに%sを設置","在空格放置%s"],
"Review": ["다시 확인","確認","查看"],
"Research maxed": ["연구 완료","研究完了","研究完成"],
"Research L%d  $%d": ["연구 L%d $%d","研究 L%d $%d","研究 L%d $%d"],
"Wheel: zoom / Middle drag: pan / Right-click: cancel": ["휠: 확대/축소 · 휠 드래그: 이동 · 우클릭: 취소","ホイール：拡縮・中ボタン：移動・右クリック：取消","滚轮：缩放 · 中键：平移 · 右键：取消"],
"Settings": ["설정","設定","设置"],
"Close": ["닫기","閉じる","关闭"],
"Fullscreen": ["전체 화면","全画面","全屏"],
"Window size": ["창 크기","画面サイズ","窗口大小"],
"Music volume": ["음악 볼륨","音楽音量","音乐音量"],
"Effects volume": ["효과음 볼륨","効果音音量","音效音量"],
"Relaxed": ["쉬움","かんたん","轻松"],
"Standard": ["보통","標準","标准"],
"Expert": ["어려움","上級","专家"],
"Save slot %d": ["저장 슬롯 %d","保存スロット %d","存档槽 %d"],
"Cloud champion": ["클라우드 챔피언","クラウド王者","云服务冠军"],
"Champion achieved!": ["최종 목표 달성!","最終目標達成！","最终目标达成！"],
"Stable days: %d/5": ["안정 운영: %d/5일","安定稼働：%d/5日","稳定运营：%d/5天"],
"9x9 facility · 4 clients · 3200 RPS · 80 reputation · 5 profitable days at 99% uptime": ["9×9 시설 · 고객 4개 · 3200 RPS · 평판 80 · 가용성 99% 및 흑자 5일","9×9施設・顧客4社・3200 RPS・評判80・稼働率99%で黒字5日","9×9设施 · 4个客户 · 3200 RPS · 声誉80 · 可用率99%且盈利5天"],
"FACILITY / %d x %d / %d%% ZOOM": ["시설 / %d×%d / 확대 %d%%","施設 / %d×%d / 拡大 %d%%","设施 / %d×%d / 缩放 %d%%"],
"CABLES  •  SERVICE FLOOR  •  UTILITIES": ["네트워크 · 서버실 · 설비","配線・サーバー室・設備","连线 · 机房 · 设施"],
"Welcome to your first data center.": ["첫 데이터센터에 오신 것을 환영합니다.","初めてのデータセンターへようこそ。","欢迎来到你的首个数据中心。"],
"Local web hosting contract activated.": ["지역 웹 호스팅 계약이 시작되었습니다.","地域ホスティング契約開始。","本地托管合同已生效。"],
"Cable removed.": ["케이블 제거 완료.","配線解除。","连线已移除。"],
"Cable connected.": ["케이블 연결 완료.","配線完了。","连线已连接。"],
"Device returned to service.": ["장비 정상 복귀.","機器復旧。","设备恢复服务。"],
"SOC: emergency traffic mitigation enabled.": ["관제: 긴급 트래픽 완화 시작.","監視：緊急通信緩和開始。","监控：启动紧急流量缓解。"],
"SOC: containment enabled.": ["관제: 위협 억제 시작.","監視：封じ込め開始。","监控：启动遏制。"],
"SOC: recovered affected devices.": ["관제: 감염 장비 복구.","監視：感染機器を復旧。","监控：已恢复受影响设备。"],
"Manual maintenance completed.": ["수동 유지보수 완료.","手動保守完了。","手动维护完成。"],
"Security team: automatic response.": ["보안팀 자동 대응.","保安チーム自動対応。","安全团队自动响应。"],
"Milestone: regional cloud champion!": ["지역 클라우드 챔피언 달성!","地域クラウド王者達成！","区域云服务冠军达成！"],
"Power shortage: capacity reduced.": ["전력 부족: 처리량 감소.","電力不足：容量低下。","电力不足：容量降低。"],
"Overheating: add cooling capacity.": ["과열: 냉각 설비를 추가하세요.","過熱：冷却設備を追加。","过热：请增加冷却设备。"],
"INSOLVENT: reduce operating costs or restart.": ["파산: 운영비를 줄이거나 다시 시작하세요.","資金不足：費用削減または再開。","破产：降低成本或重新开始。"],
"Autosave failed.": ["자동 저장 실패.","自動保存失敗。","自动保存失败。"],
"Save failed.": ["저장 실패.","保存失敗。","保存失败。"],
"No valid saved game.": ["유효한 저장 파일 없음.","有効な保存なし。","没有有效存档。"],
"Compute rack": ["서버 랙","サーバーラック","计算机架"],
"Cache cluster": ["캐시 클러스터","キャッシュクラスタ","缓存集群"],
"Network uplink": ["네트워크 업링크","回線機器","上联设备"],
"Firewall / WAF": ["방화벽 / WAF","ファイアウォール / WAF","防火墙 / WAF"],
"DDoS protection": ["DDoS 방어","DDoS防御","DDoS防护"],
"Backup vault": ["백업 저장소","バックアップ庫","备份库"],
"Security engineer": ["보안 엔지니어","保安技術者","安全工程师"],
"Load balancer": ["로드밸런서","負荷分散装置","负载均衡器"],
"Cooling unit": ["냉각기","冷却装置","冷却装置"],
"IDS sensor": ["IDS 센서","IDSセンサー","IDS传感器"],
"IPS appliance": ["IPS 장비","IPS機器","IPS设备"],
"SIEM console": ["SIEM 콘솔","SIEM端末","SIEM控制台"],
"compute": ["컴퓨팅","演算","计算"],
"efficiency": ["전력 효율","電力効率","电力效率"],
"cooling": ["냉각","冷却","冷却"],
"Mission reward: %s.": ["미션 보상: %s.","ミッション報酬：%s。","任务奖励：%s。"],
"Built %s at %s.": ["%s 설치 (%s).","%sを設置（%s）。","已安装%s（%s）。"],
"Expanded data center to %s x %s.": ["데이터센터 %s×%s 확장.","施設を%s×%sに拡張。","扩建至%s×%s。"],
"Signed: %s.": ["계약 체결: %s.","契約：%s。","已签约：%s。"],
"Cancelled: %s (-3 reputation).": ["계약 취소: %s (평판 -3).","契約解除：%s（評判-3）。","取消合同：%s（声誉-3）。"],
"SOC alert: %s.": ["관제 경보: %s.","監視警報：%s。","监控警报：%s。"],
"Device isolated: %s.": ["장비 격리: %s.","機器隔離：%s。","设备隔离：%s。"],
"Security research upgraded to L%s.": ["보안 연구 L%s 달성.","保安研究 L%s達成。","安全研究升至L%s。"],
"SOC: compromised device %s. Isolate and restore.": ["관제: 장비 %s 감염. 격리 후 복구하세요.","監視：機器%s感染。隔離して復旧。","监控：设备%s感染。隔离后恢复。"],
"Hired %s.": ["%s 채용 완료.","%sを雇用。","已雇用%s。"],
"Research started: %s.": ["연구 시작: %s.","研究開始：%s。","研究开始：%s。"],
"Research completed: %s L%s.": ["연구 완료: %s L%s.","研究完了：%s L%s。","研究完成：%s L%s。"],
"%s gained a skill level.": ["%s 능력치 성장.","%sの能力向上。","%s技能提升。"],
"Incident: %s detected!": ["장애 발생: %s!","障害検知：%s！","检测到事件：%s！"],
"Incident costs: %s.": ["장애 비용: %s.","障害費用：%s。","事件成本：%s。"],
"Incident resolved: %s.": ["장애 해결: %s.","障害解決：%s。","事件解决：%s。"],
"Simulation speed: %sx.": ["진행 속도: %s배.","速度：%s倍。","模拟速度：%s倍。"],
"Stats": ["통계","統計","统计"],
"Company analytics": ["경영 통계","経営統計","经营统计"],
"Revenue": ["매출","売上","收入"],
"Expenses": ["운영비","運営費","运营成本"],
"Period profit": ["최근 30일 수익","直近30日利益","最近30日利润"],
"Average uptime": ["평균 가용성","平均稼働率","平均可用率"],
"Advance a day to collect statistics.": ["하루를 진행하면 통계가 수집됩니다.","1日進めると統計を収集します。","推进一天以收集统计。"],
"Daily operating results. Construction and mission rewards are reflected in cash, not operating profit.": ["일일 운영 실적입니다. 건설비와 미션 보상은 운영 수익이 아닌 보유 자금에 반영됩니다.","日次運営実績。建設費と報酬は資金に反映されます。","每日运营结果。建设费用和任务奖励计入资金，而非运营利润。"],
"Build a room by selecting two opposite corners. Minimum 2x2.": ["반대편 모서리 두 곳을 선택해 방을 건설하세요. 최소 2×2.","対角の2点を選択して部屋を建設。最小2×2。","选择两个对角建造房间，最小2×2。"],
"Demolish room": ["방 철거","部屋撤去","拆除房间"],
"Toggle walls": ["벽 표시 전환","壁表示切替","切换墙体显示"],
"Open floor zones": ["개방형 구역","開放区域","开放区域"],
"Build": ["건설","建設","建造"],
"Rooms: %d": ["방: %d개","部屋：%d","房间：%d"],
"Select two opposite corners of an empty room.": ["빈 공간의 반대편 모서리를 두 곳 선택하세요.","空き区域の対角2点を選択。","选择空地的两个对角。"],
"Click a room to remove its walls and furniture.": ["철거할 방을 클릭하세요.","撤去する部屋を選択。","点击要拆除的房间。"],
"Select an existing room.": ["기존 방을 선택하세요.","既存の部屋を選択。","选择已有房间。"],
"Choose the opposite corner.": ["반대편 모서리를 선택하세요.","反対側の角を選択。","选择另一角。"],
"Room constructed.": ["방 건설 완료.","部屋建設完了。","房间建成。"],
"Room demolished.": ["방 철거 완료.","部屋撤去完了。","房间已拆除。"],
"Room needs empty space, 2x2 minimum and sufficient funds.": ["빈 공간, 최소 2×2 크기와 건설 자금이 필요합니다.","空き区域、最小2×2と資金が必要。","需要空地、至少2×2和足够资金。"],
"Room constructed: %s.": ["방 건설: %s.","部屋建設：%s。","房间建成：%s。"],
"Turn": ["회전","回転","旋转"],
"Select equipment to turn its front face.": ["장비를 선택해 전면 방향을 바꾸세요.","機器を選択して向きを変更。","选择设备以改变朝向。"],
"Equipment rotated.": ["장비 방향 변경 완료.","機器の向きを変更しました。","设备朝向已改变。"],
"Select a rotatable device.": ["회전 가능한 장비를 선택하세요.","回転可能な機器を選択。","选择可旋转设备。"],
"Ambience volume": ["환경음 볼륨","環境音音量","环境音音量"],
"Exterior": ["외관","外観","外观"],
"Interior": ["실내","室内","室内"],
"Auto light": ["자동 조명","自動照明","自动照明"],
"Daylight": ["주간","昼","白天"],
"Night": ["야간","夜","夜间"],
"Build tools": ["건설 도구","建設ツール","建造工具"],
"Device": ["장비","機器","设备"],
"Equipment details": ["장비 상세 정보","機器詳細","设备详情"],
"Select installed equipment.": ["설치된 장비를 선택하세요.","設置済み機器を選択。","选择已安装的设备。"],
"Sell equipment": ["장비 판매","機器売却","出售设备"],
"Confirm sale": ["판매 확정","売却確定","确认出售"],
"Sale returns 60% of purchase price and removes linked cables. Infected devices must be restored first.": ["구매가의 60%를 환급하고 연결 케이블을 제거합니다. 감염 장비는 먼저 복구하세요.","購入額の60%を返金し配線を解除。感染機器は先に復旧してください。","退还购买价的60%并移除连线。感染设备须先恢复。"],
"Status": ["상태","状態","状态"],
"Purchase price": ["구매가","購入価格","购买价格"],
"Daily upkeep": ["일일 유지비","日次維持費","每日维护费"],
"Power": ["전력","電力","功率"],
"Cables": ["케이블","配線","连线"],
"Infected": ["감염","感染","感染"],
"Isolated": ["격리","隔離","隔离"],
"Online": ["정상 연결","接続中","在线"],
"Offline": ["연결 끊김","未接続","离线"],
"Service restored": ["장애 종료","障害終了","故障结束"],
"Sold %s for %s.": ["%s 판매: %s.","%sを%sで売却。","出售%s，获得%s。"],
"Hide equipment": ["장비 목록 접기","機器一覧を隠す","隐藏设备"],
"Show equipment": ["장비 목록 펼치기","機器一覧を表示","显示设备"],
"Focus": ["집중 보기","集中表示","专注视图"],
"Exit focus": ["집중 보기 종료","集中表示終了","退出专注"],
"Overview": ["종합","概要","总览"],
"Operations overview": ["통합 운영 현황","運用ダッシュボード","运营总览"],
"Overhead trays": ["천장 케이블 트레이","天井ケーブルトレイ","顶部线槽"],
"Capacity": ["처리 용량","処理容量","处理容量"],
"Availability": ["가용성","稼働率","可用性"],
"Incident": ["장애","障害","事件"]
}

static func phrase(key: String, locale: String) -> String:
	var index := LANGS.find(locale)-1
	if index<0 or not WORDS.has(key):
		return key
	return WORDS[key][index]

const LOG_PATTERNS = ["Sold %s for %s.","Room constructed: %s.","Mission reward: %s.","Built %s at %s.","Expanded data center to %s x %s.","Signed: %s.","Cancelled: %s (-3 reputation).","SOC alert: %s.","Device isolated: %s.","Security research upgraded to L%s.","SOC: compromised device %s. Isolate and restore.","Hired %s.","Research started: %s.","Research completed: %s L%s.","%s gained a skill level.","Incident: %s detected!","Incident costs: %s.","Incident resolved: %s.","Simulation speed: %sx."]

static func log_line(line: String, locale: String) -> String:
	if locale=="en":
		return line
	var prefix := ""
	var message := line
	if line.begins_with("D") and line.contains("  "):
		var split := line.find("  ")+2
		prefix = line.left(split)
		message = line.substr(split)
	if WORDS.has(message):
		return prefix+phrase(message,locale)
	for pattern in LOG_PATTERNS:
		var parts: PackedStringArray = pattern.split("%s")
		var regex := RegEx.new()
		var expression := "^"
		for i in range(parts.size()):
			var literal: String = parts[i]
			for symbol in ["\\",".","(",")","$","[","]","+","?","*","^","|"]:
				literal = literal.replace(symbol,"\\"+symbol)
			expression += literal
			if i<parts.size()-1:
				expression += "(.+?)"
		if regex.compile(expression+"$")!=OK:
			continue
		var result := regex.search(message)
		if result:
			var values: Array = []
			for i in range(1,result.get_group_count()+1):
				values.append(phrase(result.get_string(i),locale))
			return prefix+(phrase(pattern,locale) % values)
	return line
