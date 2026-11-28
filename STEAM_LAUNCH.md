# Steam launch preparation — RC28
Status: development candidate only; no release package, Steam upload, Steam app creation or store publication.
## Store description draft (English)
Build a tiny data center into a global cloud company. Design and connect server racks, manage power and cooling, defend against cyber incidents, hire specialist staff, and decide which customer contracts your infrastructure can actually support. Invest in AI workloads and regional facilities as your company grows. Play six campaign chapters, five timed challenges/disaster scenarios, or build at your own pace in sandbox and endless mode. Four interface languages: English, Korean, Japanese, Simplified Chinese (native review pending).
Suggested tags to review: Management, Tycoon, Simulation, Building, Strategy, Isometric, Singleplayer. Price hypothesis only: KRW 14,900–19,900; decide after demo feedback and market research.
## Store description draft (Korean)
작은 서버실에서 시작해 글로벌 클라우드 기업으로 성장하세요. 서버와 네트워크를 설계하고 전력·냉각을 관리하며, 사이버 장애를 복구하고 전문 직원을 고용하세요. 고객의 추가 트래픽과 SLA를 감당할 수 있을지 판단하고, AI 인프라와 해외 거점으로 사업을 확장하세요. 6개 캠페인, 5개 도전·재난 시나리오, 샌드박스와 무한 모드에서 자신만의 경영 전략을 펼치세요.
## Graphics and trailer
Source: https://partner.steamgames.com/doc/store/assets/standard
CI generates draft header (920×430), small (462×174), main (1232×706) and vertical (748×896) capsules from original procedural art and the existing logo. Review readability at small sizes and visual quality before uploading. The store screenshot route captures real campaign states at 1920×1080; do not substitute concept art for gameplay. Review all six captures before choosing.
60-second trailer storyboard (not a rendered video): 0–8s first facility and connected racks; 8–18s expanding capacity and contract selection; 18–28s blackout and backup power; 28–38s security response; 38–48s GPU infrastructure and AI contracts; 48–56s international cloud operation; 56–60s title and wishlist call-to-action after store page exists. Use actual gameplay recording and project audio only. No invented awards or performance claims.
## Achievements
`src/launch_profile.gd` defines 23 stable IDs. Local unlocks are persisted; an account-level Steamworks adapter, callbacks and server-side configuration are not implemented. Register IDs and localized names/descriptions in Steamworks, implement a compatible SDK adapter, confirm stats readiness, submit unlocks, retry failed StoreStats and verify offline-to-online behavior. Do not use a public test app ID for release.
Official reference: https://partner.steamgames.com/doc/features/achievements/ach_guide
## Steam Auto-Cloud proposal
Official reference: https://partner.steamgames.com/doc/features/cloud?language=english
Windows default Godot data root: WinAppDataRoaming; subdirectory `Godot/app_userdata/Data Center Tycoon`. Verify with ProjectSettings.globalize_path("user://") on an exported Windows build before configuration. Configure separate exact filename patterns (not recursive):
- server_panic_v1.json
- autosave.json
- slot_2_manual.json
- slot_2_auto.json
- slot_3_manual.json
- slot_3_auto.json
Exclude .tmp, .bak, settings.cfg (machine-specific settings and local achievement progress), demo/, old SERVER PANIC directory. This proposal syncs company saves, not local profile or options. Cloud is NOT enabled yet. Verify same-account two-PC synchronization, conflict handling, offline changes, restore and save size/quota before release.
## Demo
Run Godot with `-- --demo` or configure a separate exported build with custom feature demo. Chapter 1 only; progression stops upon winning, ordinary UI cannot start later chapters, and save/settings paths are separate under user://demo/. This is a preview configuration, not a DRM boundary or public Steam demo. No separate demo executable or depot is published. Verify installation, restart, saving/loading and full-game separation manually.
## Release gates
- [ ] RC28 CI success and actual screenshot/capsule review
- [ ] Human playtests: 30 min onboarding, 2-hour mid-game, 10-hour session; feedback and balance fixes
- [ ] Physical Windows 10/11 PC benchmarks and 4K UI review. RC27 software CI measured roughly 17–23 FPS; no minimum hardware requirements or 60 FPS promise yet.
- [ ] Listen to audio; native language review; accessibility and mouse/keyboard usability
- [ ] Confirm all asset rights and final branding
- [ ] Steamworks partner account, app ID and fee, store metadata and age/content questionnaire, pricing and territories
- [ ] Steamworks runtime integration, achievement verification and cloud setup
- [ ] Final capsule approval, recorded trailer and demo review
- [ ] Owner explicitly authorizes release packaging, depot upload and submission
- [ ] Store/build review and explicit release decision
