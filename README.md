# 鏅鸿垗鑱斿姩 LinkLab

闈㈠悜鏅鸿兘瀹胯垗鐨勮嚜鍔ㄥ寲瑙勫垯缂栨帓涓庢ā鎷熸紨缁?App銆傜敤鎴疯皟鏁存俯搴︺€佹箍搴︺€佸厜鐓т笁涓ā鎷熶紶鎰熷櫒锛屽垱寤?缂栬緫鍚仠鑷姩鍖栬鍒欙紝杩愯鈥滅値鐑崍鍚庘€濃€滄疆婀垮鏅氣€濅袱缁勫満鏅紝瑙傚療鍥涚被璁惧鐨勮仈鍔ㄣ€佹墽琛岄『搴忓拰鍐茬獊澶勭悊锛涜鍒欍€佽澶囥€佺幆澧冧笌鎵ц璁板綍鍏ㄩ儴鍐欏叆 RDB锛岄€€鍑洪噸寮€鍙仮澶嶃€?

## 寮€鍙戠幆澧?

- DevEco Studio 5.0.5锛孒armonyOS SDK API 17
- ArkTS / ArkUI Stage 妯″瀷
- 娴嬭瘯锛欯ohos/hypium 1.0.21
- 璁惧锛欻armonyOS 5.0.5锛圓PI 17锛夋ā鎷熷櫒锛?260脳2720

## 鍔熻兘

- 3 椤规ā鎷熺幆澧冿細娓╁害 0鈥?5 掳C銆佹箍搴?0鈥?00 %銆佸厜鐓?0鈥?200 lux
- 4 绫昏澶囷細鐓ф槑鐏€侀鎵囥€佺獥甯樸€佸姞婀垮櫒锛屾敮鎸佹墜鍔ㄥ紑鍏充笌妗ｄ綅/寮€搴?
- 5 鏉￠缃鍒欙紝鍏朵腑鈥滄殫鍏夌収鏄庘€濈敱鍏夌収鍜屾箍搴︿袱涓潯浠跺叡鍚屽喅瀹?
- 瑙勫垯鏂板銆佺紪杈戙€佸惎鍋溿€佸垹闄わ紱浼樺厛绾?1鈥?9
- 鍐茬獊澶勭悊锛氭暟瀛楄秺灏忎紭鍏堢骇瓒婇珮锛涘悓涓€璁惧宸茶楂樹紭鍏堢骇瑙勫垯鍗犵敤鏃讹紝浣庝紭鍏堢骇鍔ㄤ綔璺宠繃骞惰褰曞師鍥?
- 2 缁勫満鏅細鐐庣儹鍗堝悗锛?3 掳C / 60 % / 800 lux锛夈€佹疆婀垮鏅氾紙25 掳C / 85 % / 50 lux锛?
- 姣忔婕旂粌璁板綍瑙﹀彂瑙勫垯銆佸姩浣滈『搴忋€佽澶囧彉鍖栦笌鍐茬獊
- RDB 鎸佷箙鍖栵細RuleItem銆丏eviceItem銆丒nvItem銆丷unLog

## 杩愯

1. 鐢?DevEco Studio 鎵撳紑鏈洰褰曪紝Sync銆?
2. 杩炴帴 API 17 妯℃嫙鍣紝閫夋嫨 entry 杩愯銆?

鍛戒护琛屾瀯寤猴紙Windows锛岃矾寰勪笉鑳藉惈涓枃锛夛細

```powershell
$env:DEVECO_SDK_HOME='D:\deveco\DevEco Studio\sdk'
$env:JAVA_HOME='D:\deveco\DevEco Studio\jbr'
$env:NODE_HOME='D:\deveco\DevEco Studio\tools\node'
$env:HVIGOR_USER_HOME='D:\deveco\LinkLab\.hvigor_home'
$env:Path="D:\deveco\DevEco Studio\tools\node;D:\deveco\DevEco Studio\jbr\bin;$env:Path"
hvigorw --mode module -p product=default -p buildMode=debug assembleHap --no-daemon
```

## 娴嬭瘯

```powershell
hvigorw --mode module -p module=entry@ohosTest -p product=default -p buildMode=debug assembleHap --no-daemon
hdc install -r entry/build/default/outputs/default/entry-default-unsigned.hap
hdc install -r entry/build/default/outputs/ohosTest/entry-ohosTest-unsigned.hap
hdc shell aa test -b com.example.linklab -m entry_test -s unittest OpenHarmonyTestRunner -w 120000
```

12 鏉¤澶囩娴嬭瘯瑕嗙洊姝ｅ父銆佽竟鐣屻€佸紓甯搞€佸弻鏉′欢銆佷紭鍏堢骇鍐茬獊銆佺鐢ㄨ鍒欎笌绌鸿鍒欙紱鍘熷杈撳嚭瑙?`docs/test-output.txt`銆?

## 杩愯褰曞睆

[![鐐瑰嚮鎾斁杩愯褰曞睆](https://raw.githubusercontent.com/xxt1230612/LinkLab/master/docs/screenshots/01_hot.png)](https://github.com/xxt1230612/LinkLab/blob/master/docs/LinkLab-demo.mp4)

<video src="https://raw.githubusercontent.com/xxt1230612/LinkLab/master/docs/LinkLab-demo.mp4" poster="https://raw.githubusercontent.com/xxt1230612/LinkLab/master/docs/screenshots/01_hot.png" controls width="100%"></video>

> 鑻ユ祻瑙堝櫒涓嶆敮鎸佸唴宓屾挱鏀撅紝鐐瑰嚮涓婃柟鎴浘鎴?[鐩存帴鎵撳紑褰曞睆](https://github.com/xxt1230612/LinkLab/blob/master/docs/LinkLab-demo.mp4)銆?

## 鎴浘

- `docs/screenshots/01_hot.png`锛氱値鐑崍鍚庯紝椋庢墖 3銆佺獥甯?80銆佸啿绐佽烦杩?
- `docs/screenshots/02_humid.png`锛氭疆婀垮鏅氾紝鍔犳箍鍣?2
- `docs/screenshots/03_rules.png`锛? 鏉¤鍒欎笌缂栬緫鍣?
- `docs/screenshots/04_restart.png`锛氶€€鍑洪噸寮€鍚庣幆澧?璁惧/鏃ュ織鎭㈠
- `docs/screenshots/05_tests.png`锛?2 鏉℃祴璇曞叏閮ㄩ€氳繃
- `docs/screenshots/06_arch.png`锛氱郴缁熸灦鏋勫浘
- `docs/LinkLab-demo.mp4`锛?0 绉掔湡瀹炶繍琛屽綍灞忥紙妯℃嫙鍣級

## 鐩綍

```
entry/src/main/ets/common/Models.ets       鏁版嵁妯″瀷
entry/src/main/ets/common/RuleEngine.ets   瑙勫垯鏍￠獙銆佹墽琛屻€佸啿绐佽鍐?
entry/src/main/ets/common/LinkStore.ets    RDB 鎸佷箙鍖栦笌榛樿鏁版嵁
entry/src/main/ets/pages/Index.ets         鎺у埗鍙般€佽鍒欎笌鏃ュ織銆佺紪杈戝櫒
entry/src/ohosTest/ets/test/               12 鏉?Hypium 娴嬭瘯
docs/杞欢闇€姹傝鏄庝功.md                     闇€姹傘€佹帴鍙ｃ€佹暟鎹€侀獙鏀?
```

## GitHub

GitHub 璐﹀彿锛歚xxt1230612`锛涗粨搴撳湴鍧€锛歚https://github.com/xxt1230612/LinkLab`锛堝凡鍒涘缓骞舵帹閫侊級銆傚綋鍓嶇洰褰曞彲鐩存帴浣滀负浠撳簱鏍圭洰褰曟帹閫侊細

```bash
git init
git add .
git commit -m "feat: LinkLab smart dorm automation"
git branch -M main
git remote add origin <浣犵殑浠撳簱鍦板潃>
git push -u origin main
```

> 杩滅▼浠撳簱锛歨ttps://github.com/xxt1230612/LinkLab 锛岄粯璁ゅ垎鏀?master銆傛姤鍛婁笌瀛︿範閫氱瓟妗堝～鍐欏悓涓€閾炬帴涓庤处鍙枫€?
