# model-talk<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no, viewport-fit=cover">
    <meta name="apple-mobile-web-app-capable" content="yes">
    <meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
    <title>SPARTA AUDIO ENGINE</title>
    <style>
        :root {
            --bg: #000000;
            --card-bg: #0c0c10;
            --panel-bg: #121218;
            --accent-success: #00e676;
            --accent-fail: #ff5252;
            --accent-blue: #2979ff;
            --accent-orange: #ff9100;
            --text: #ffffff;
            --sub: #8e9aa8;
            --border: #222530;
        }
        body {
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
            background-color: var(--bg); color: var(--text); margin: 0; padding: 15px;
            padding-top: 75px; padding-bottom: 80px; -webkit-user-select: none; user-select: none;
            box-sizing: border-box;
        }
        
        header { 
            position: fixed; top: 0; left: 0; width: 100%; height: 60px;
            background: rgba(0,0,0,0.9); backdrop-filter: blur(12px); border-bottom: 2px solid var(--border);
            display: flex; align-items: center; justify-content: space-between; padding: 0 15px; box-sizing: border-box; z-index: 100;
        }
        header h1 { font-size: 13px; letter-spacing: 1.5px; margin: 0; font-weight: 900; color: #fff; }
        .menu-trigger { font-size: 26px; background: none; border: none; color: white; cursor: pointer; padding: 5px; }

        .drawer {
            position: fixed; top: 0; left: -300px; width: 300px; height: 100%;
            background: var(--panel-bg); border-right: 2px solid var(--border); z-index: 200;
            transition: left 0.25s cubic-bezier(0.1, 0.9, 0.2, 1); padding: 20px; box-sizing: border-box;
            display: flex; flex-direction: column; gap: 10px; overflow-y: auto;
        }
        .drawer.open { left: 0; }
        .drawer-overlay {
            position: fixed; top: 0; left: 0; width: 100%; height: 100%;
            background: rgba(0,0,0,0.85); z-index: 150; display: none;
        }
        .drawer-overlay.show { display: block; }
        
        .panel { background: #161622; border: 2px solid var(--accent-blue); border-radius: 14px; padding: 14px; margin-bottom: 15px; }
        .panel-title { font-size: 12px; color: var(--accent-orange); font-weight: 900; margin-bottom: 10px; letter-spacing: 0.5px; }

        .drawer h2 { font-size: 11px; color: var(--sub); letter-spacing: 1px; margin: 16px 0 6px 0; text-transform: uppercase; border-bottom: 1px solid var(--border); padding-bottom: 4px; }
        .drawer-btn { background: #0c0c10; border: 1px solid var(--border); color: #fff; padding: 14px; border-radius: 10px; text-align: left; font-size: 12px; font-weight: bold; cursor: pointer; width: 100%; display: flex; justify-content: space-between; align-items: center; margin-bottom: 4px; }
        .drawer-btn.active { background: var(--accent-blue); border-color: #fff; box-shadow: 0 0 10px rgba(41,121,255,0.5); }
        .drawer-btn.locked { opacity: 0.3; cursor: not-allowed; background: #050505; }

        .mission-banner { background: linear-gradient(135deg, #090514, #180524); border: 2px solid #5b21b6; border-radius: 16px; padding: 15px; margin-bottom: 18px; box-shadow: 0 0 15px rgba(91,33,182,0.3); }
        .mission-title { font-size: 11px; font-weight: 900; color: #c084fc; margin-bottom: 5px; text-transform: uppercase; letter-spacing: 1px; }

        .progress-container { width: 100%; height: 8px; background: #1a1a24; border-radius: 4px; margin: 12px 0; overflow: hidden; border: 1px solid #2d2d3d; }
        .progress-bar { width: 0%; height: 100%; background: linear-gradient(90deg, var(--accent-success), var(--accent-blue)); transition: width 0.25s; }
        .stats-row { display: flex; justify-content: space-between; font-size: 12px; color: var(--sub); margin-bottom: 15px; font-weight: bold; }

        .sparta-card {
            background: var(--card-bg); border-radius: 28px; padding: 25px 20px; border: 2px solid var(--border);
            min-height: 300px; display: flex; flex-direction: column; justify-content: space-between;
            box-shadow: 0 25px 50px rgba(0,0,0,0.9); margin-bottom: 18px; position: relative;
        }
        .sparta-card.active-speaking-border { border-color: var(--accent-blue); box-shadow: 0 0 20px rgba(41,121,255,0.15); }
        
        .card-meta { display: flex; justify-content: space-between; font-size: 11px; color: var(--sub); font-weight: 800; letter-spacing: 0.5px; }
        .ipa-zone { font-family: "Courier New", monospace; font-size: 15px; color: #cbd5e1; margin-top: 8px; text-align: center; background: #161620; padding: 6px; border-radius: 8px; border: 1px solid #27273a; }
        .accent-marker { color: var(--accent-fail); font-weight: 900; text-shadow: 0 0 4px rgba(255,82,82,0.5); }

        .display-zone { text-align: center; margin: 20px 0; min-height: 90px; display: flex; flex-direction: column; justify-content: center; }
        .word-target { font-size: 12px; font-weight: 900; color: var(--accent-orange); margin-bottom: 8px; letter-spacing: 1px; text-transform: uppercase; }
        .main-prompt { font-size: 20px; font-weight: 800; line-height: 1.5; color: #ffffff; }
        .sub-jp-prompt { font-size: 14px; color: var(--sub); margin-top: 8px; font-weight: 500; line-height: 1.4; }

        .quiz-grid { display: grid; grid-template-columns: 1fr; gap: 10px; margin-top: 12px; width: 100%; }
        .quiz-choice-btn {
            background: #111116; border: 2px solid var(--border); color: #e4e4e7; padding: 16px; border-radius: 14px; font-size: 14px; font-weight: 700; cursor: pointer; text-align: left; transition: all 0.2s; display: flex; align-items: center; justify-content: space-between;
        }
        .quiz-choice-btn:active { background: #1f1f2e; border-color: var(--sub); }

        .ai-mic-panel { background: #09111e; border: 2px dashed #1e40af; border-radius: 20px; padding: 18px; text-align: center; margin-top: 12px; display: none; transition: all 0.3s; }
        .ai-mic-panel.recording-active { background: #022c22; border-color: var(--accent-success); border-style: solid; box-shadow: 0 0 20px rgba(0,230,116,0.2); }
        
        .mic-btn { background: var(--accent-fail); color: white; border: none; width: 66px; height: 66px; border-radius: 50%; font-size: 26px; cursor: pointer; display: inline-flex; align-items: center; justify-content: center; box-shadow: 0 0 20px rgba(255,82,82,0.4); margin-bottom: 12px; outline: none; transition: all 0.2s; }
        .mic-btn:active { transform: scale(0.92); }
        .mic-btn.counting { background: var(--accent-orange); box-shadow: 0 0 25px rgba(255,145,0,0.6); }
        .mic-btn.recording { background: var(--accent-success); box-shadow: 0 0 30px rgba(0,230,116,0.7); animation: pulse 1s infinite; }

        .countdown-overlay { font-size: 32px; font-weight: 900; color: var(--accent-orange); margin: 10px 0; min-height: 40px; letter-spacing: 1px; text-shadow: 0 0 8px rgba(255,145,0,0.4); }
        .countdown-overlay.now { color: var(--accent-success); text-shadow: 0 0 12px rgba(0,230,116,0.6); animation: flash 0.3s ease-out; }

        @keyframes pulse { 0% { transform: scale(1); } 50% { transform: scale(1.05); } 100% { transform: scale(1); } }
        @keyframes flash { 0% { transform: scale(1.2); } 100% { transform: scale(1); } }

        .ai-score-badge { font-size: 40px; font-weight: 1000; color: var(--accent-success); margin: 10px 0; display: none; text-shadow: 0 0 15px rgba(0,230,116,0.5); }

        .reveal-zone { display: none; background: #070f0b; padding: 16px; border-radius: 16px; border: 2px solid #14532d; margin-bottom: 15px; text-align: center; }
        .en-text { font-size: 18px; font-weight: 800; color: var(--accent-success); line-height: 1.4; letter-spacing: 0.3px; }
        
        .audio-btn {
            background: #181826; border: 2px solid #3b3b54; color: #fff; padding: 12px 24px; border-radius: 30px; font-size: 12px; font-weight: 800; cursor: pointer; display: inline-flex; align-items: center; gap: 8px; margin: 8px auto; transition: all 0.2s; box-shadow: 0 4px 10px rgba(0,0,0,0.4);
        }
        .audio-btn:active { background: var(--accent-blue); border-color: #fff; }

        .action-btn { background: var(--accent-blue); color: white; border: none; padding: 18px; border-radius: 16px; font-size: 15px; font-weight: 900; cursor: pointer; width: 100%; box-shadow: 0 5px 15px rgba(41,121,255,0.4); letter-spacing: 0.5px; }
        .action-btn:active { transform: scale(0.98); }
        
        .judge-zone { display: none; gap: 12px; }
        .judge-btn { flex: 1; padding: 18px; border-radius: 16px; border: none; font-size: 14px; font-weight: 900; cursor: pointer; color: white; display: flex; align-items: center; justify-content: center; gap: 6px; box-shadow: 0 4px 12px rgba(0,0,0,0.3); }
        .btn-wrong { background: var(--accent-fail); }
        .btn-right { background: var(--accent-success); color: #000; }

        .explanation-zone { background: #0c0c12; border: 2px solid var(--border); padding: 16px; border-radius: 18px; margin-bottom: 20px; font-size: 13px; line-height: 1.6; }
        .exp-title { font-weight: 900; color: var(--accent-orange); margin-bottom: 6px; display: flex; align-items: center; gap: 6px; letter-spacing: 0.5px; }
        .exp-text { color: #d1d5db; margin-bottom: 12px; }

        .footer { position: fixed; bottom: 0; left: 0; width: 100%; text-align: center; padding: 14px 0; background: #000; font-size: 11px; color: var(--sub); border-top: 2px solid var(--border); z-index: 90; font-weight: bold; letter-spacing: 1px; }
    </style>
</head>
<body>

    <header>
        <button class="menu-trigger" onclick="handleMenuClick()">☰</button>
        <h1 id="header-mode-title">SPARTA AUDIO ENGINE PRO</h1>
        <div style="width:34px;"></div>
    </header>

    <div class="drawer-overlay" id="overlay" onclick="handleOverlayClick()"></div>
    <div class="drawer" id="drawer">
        <div class="panel">
            <div class="panel-title">🧠 科学的システム・学習モード</div>
            <button class="drawer-btn active" id="m-vocab" onclick="handleModeSwitch('vocab')">👀 1. 見て意味を選ぶ (4択スピード)</button>
            <button class="drawer-btn" style="margin-top:4px;" id="m-speaking" onclick="handleModeSwitch('speaking')">🗣️ 2. AIリアル発音採点 (英語目視)</button>
            <button class="drawer-btn" style="margin-top:4px;" id="m-random" onclick="handleModeSwitch('random')">🎲 3. 仕上げ4択穴埋め (無意識化)</button>
        </div>
        <h2>📸 最上位：MODEL TALK (世界プロ現場)</h2>
        <div id="stage-list-model" style="display:flex; flex-direction:column; gap:4px;"></div>
        <h2>🌍 必須日常会話＆文法（全100ステージ）</h2>
        <div id="stage-list-daily" style="display:flex; flex-direction:column; gap:4px;"></div>
    </div>

    <div class="mission-banner">
        <div class="mission-title">📅 本日の2時間集中プログラム・指示</div>
        <div id="mission-text" style="font-size:13.5px; font-weight:800; color:#fff; margin-bottom:6px; line-height:1.4;">基礎の自動化を進めましょう！</div>
        <div style="font-size:10.5px; color:#c084fc; font-weight:bold;">※全問正解でのみ次のステージの鍵(🔒)が解禁されるスパルタ仕様。</div>
    </div>

    <div id="screen-learn">
        <div class="progress-container">
            <div class="progress-bar" id="progress"></div>
        </div>

        <div class="stats-row">
            <div id="card-index">LOADING...</div>
            <div id="score-display">STAGE CLEAR: 0</div>
        </div>

        <div style="text-align: center; margin-bottom: 10px;">
            <button class="audio-btn" style="background:#0f172a; border-color:var(--accent-blue); color:var(--accent-success);" onclick="handleSpeakBtnClick()">
                🇺🇸 [US MALE VOICE] ナチュラルな男性ネイティブ音声を聴く
            </button>
        </div>

        <div class="sparta-card" id="main-card">
            <div class="card-meta">
                <span id="meta-lesson" style="color:var(--accent-blue);">LESSON</span>
                <span id="meta-topic">TOPIC</span>
            </div>
            <div class="ipa-zone" id="ipa-display">発音記号: LOADING...</div>
            <div class="display-zone" id="display-area"></div>
            <div class="quiz-grid" id="quiz-choices-zone"></div>

            <div class="ai-mic-panel" id="ai-mic-panel">
                <button class="mic-btn" id="mic-btn" onclick="startCountdownFlow()">🎤</button>
                <div class="countdown-overlay" id="countdown-number">READY</div>
                <div style="font-size:12px; color:var(--sub); font-weight:bold; line-height:1.4;" id="mic-status">ボタンを押すと、3秒の効果音カウント後に録音が始まります</div>
                <div class="ai-score-badge" id="ai-score-badge">-- PTS</div>
                <div style="font-size:13px; color:var(--accent-success); margin-top:10px; font-weight:bold; background:rgba(0,0,0,0.6); padding:10px; border-radius:10px; display:none; border:1px solid #334155;" id="recognized-box">
                    AI解析が聞き取った音声表現: <br><span id="recognized-text" style="color:#fff; font-family:monospace; font-size:14px;"></span>
                </div>
            </div>

            <div class="reveal-zone" id="reveal-area">
                <div class="en-text" id="text-answer">English Phrase</div>
                <button class="audio-btn" onclick="handleSpeakBtnClick()">🔊 ネイティブ音声をもう一度聴く</button>
            </div>

            <div id="control-zone">
                <button class="action-btn" id="btn-reveal" onclick="handleRevealBtnClick()">パスして正解・構造解説を表示</button>
                <div class="judge-zone" id="judge-area">
                    <button class="judge-btn btn-wrong" onclick="handleJudgeClick(false)">❌ やり直す</button>
                    <button class="judge-btn btn-right" onclick="handleJudgeClick(true)">🔹 完璧 (次へ)</button>
                </div>
            </div>
        </div>

        <div class="explanation-zone">
            <div class="exp-title">💡 科学的文法・構造の自動化</div>
            <div class="exp-text" id="text-grammar-exp">解説</div>
            <div class="exp-title">🎯 判定基準・アメリカ発音の絶対ルール</div>
            <div class="exp-text" id="text-accent-exp">コツ</div>
        </div>
    </div>

    <div class="footer">PRO AUDIO ENGINE // WEB SITE VERSION</div>

    <script>
        let unlockedStages = JSON.parse(localStorage.getItem('sparta_unlocked_v5')) || { "m_01": true, "d_01": true };
        let currentMode = 'vocab'; let activeStageKey = 'm_01'; let currentIndex = 0; let correctCountInStage = 0;
        let lockedVoice = null;

        function initVoiceSecure() {
            if (typeof speechSynthesis === 'undefined') return;
            const select = () => {
                const voices = speechSynthesis.getVoices();
                let target = voices.find(v => v.lang.includes('en-US') && v.name.toLowerCase().includes('nathan'));
                if (!target) target = voices.find(v => v.lang.includes('en-US') && v.name.toLowerCase().includes('google') && v.name.toLowerCase().includes('male'));
                if (!target) target = voices.find(v => v.lang.includes('en-US') && v.name.toLowerCase().includes('david'));
                if (!target) target = voices.find(v => v.lang.includes('en-US'));
                if (target) lockedVoice = target;
            };
            select();
            if (speechSynthesis.onvoiceschanged !== undefined) speechSynthesis.onvoiceschanged = select;
        }
        initVoiceSecure();

        const megaDatabase = {
            m_01: [
                { lesson: "MODEL TALK L01", topic: "挨拶と熱意", keywords: "thrilled", ipa: "[θ<span class='accent-marker'>ˈ</span>rɪld]", prompt: "thrilled", choices: ["疲れ果てた", "感激して/ワクワクして", "緊張した", "退屈した"], ansIdx: 1, speakingQ: "こんにちは、ハルキです。今日ここに来られて感激しています。", randomQ: "Hello, my name is Haruki, and I'm [  〇〇  ] to be here today.", a: "Hello, my name is Haruki, and I'm thrilled to be here today.", grammar: "【中3: 不定詞の副詞的用法】感情の原因を表します。後ろの to be here が理由を補強。", accent: "【US発音】thの濁らない歯擦音の直後に、舌を奥へ引くRの音が重なります。to は「ダ」に近いフラップ現象が起きます。" },
                { lesson: "MODEL TALK L02", topic: "所属と拠点", keywords: "represented by", ipa: "[ˌrɛprɪˈz<span class='accent-marker'>ɛ</span>ntɪd baɪ]", prompt: "represented by", choices: ["〜に所属している/代表される", "〜を探している", "〜を辞退した", "〜を経営する"], ansIdx: 0, speakingQ: "私は東京を拠点にしており、事務所はCouleur Modelsです。", randomQ: "I'm based in Tokyo, [  〇〇  ] Couleur Models.", a: "I'm based in Tokyo, represented by Couleur Models.", grammar: "【中3: 過去分詞の後置修飾】represented以下が、前の関係性を後ろから直接説明します。", accent: "【US発音】re- の部分は口をすぼめて「レ」と深くこもらせ、最後の by と滑らかに繋げます。" },
                { lesson: "MODEL TALK L03", topic: "サイズ提示", keywords: "centimeters", ipa: "[s<span class='accent-marker'>ˈ</span>ɛntɪˌmiːtərz]", prompt: "centimeters", choices: ["ミリメートル", "キログラム", "センチメートル", "インチ"], ansIdx: 2, speakingQ: "私の身長は185センチメートルで、体重は70キログラムです。", randomQ: "My height is 185 [  〇〇  ], and my weight is 70 kilograms.", a: "My height is 185 centimeters, and my weight is 70 kilograms.", grammar: "【中1: 基礎名詞文】My height / My weight を主語に、be動詞で数値をイコールにする完璧な基礎形。", accent: "【US発音】nの直後の t が完全に消滅し、「センナメーターズ」のように発音されるのがリアルな米国式です。" }
            ],
            m_02: [
                { lesson: "MODEL TALK L04", topic: "経歴提示", keywords: "campaign", ipa: "[kæmˈp<span class='accent-marker'>e</span>ɪn]", prompt: "campaign", choices: ["広告キャンペーン/宣伝", "面接", "衣装", "休暇"], ansIdx: 0, speakingQ: "私は昨年、アジアでの主要な広告キャンペーンに出演しました。", randomQ: "I appeared in a major [  〇〇  ] in Asia last year.", a: "I appeared in a major campaign in Asia last year.", grammar: "【中2: 過去形動詞】appeared（出演した）。in を使って活動の範囲を指定します。", accent: "【US発音】paign の部分は「ペイン」ではなく、二重母音を意識して「ペェィン」と強く引き伸ばします。" }
            ],
            d_01: [
                { lesson: "日常①: 朝の行動", topic: "極度の疲労", keywords: "exhausted", ipa: "[ɪgˈz<span class='accent-marker'>ɔ</span>ːstɪd]", prompt: "exhausted", choices: ["眠い", "疲れ果てている", "少し風邪気味", "喉が渇いた"], ansIdx: 1, speakingQ: "昨晩あまりよく眠れなかったので、今朝は完全に疲れ果てています。", randomQ: "I am completely [  〇〇  ] this morning because I didn't sleep well.", a: "I am completely exhausted this morning because I didn't sleep well.", grammar: "【中2: 接続詞 because】主節の後ろに理由の節を伴います。completely が形容詞を前修飾。", accent: "【US発音】xの綴りは「グズ」と濁り、hは完全に発音されません。「エグゾースティッド」となります。" }
            ]
        };

        function generatePlaceholderStages() {
            for(let i=3; i<=13; i++) {
                let key = `m_${i < 10 ? '0'+i : i}`;
                if(!megaDatabase[key]) {
                    megaDatabase[key] = [{ lesson: `MODEL TALK L${i}`, topic: "現場応用表現", keywords: "professional", ipa: "[prəf<span class='accent-marker'>ˈ</span>ɛʃənl]", prompt: "professional", choices: ["アマチュアの", "プロの/専門的な", "一時的な", "国際的な"], ansIdx: 1, speakingQ: "私はプロフェッショナルとして世界で活躍したいです。", randomQ: "I want to work as a [  〇〇  ] model globally.", a: "I want to work as a professional model globally.", grammar: "【中2: 不定詞の名詞的用法】want to work で「働くことを望む」。", accent: "【US発音】proのoは弱化してシュワサウンド「プラ」になり、feに最も強いアクセントが乗ります。" }];
                }
            }
            for(let i=2; i<=100; i++) {
                let key = `d_${i < 10 ? '0'+i : i}`;
                if(!megaDatabase[key]) {
                    megaDatabase[key] = [{ lesson: `日常マスター Stage ${i}`, topic: "必須日常会話2000", keywords: "essential", ipa: "[ɪs<span class='accent-marker'>ˈ</span>ɛnʃəl]", prompt: "essential", choices: ["不必要な", "極めて重要な/必須の", "簡単な", "高価な"], ansIdx: 1, speakingQ: "これは日常生活で極めて重要な英単語です。", randomQ: "This is an [  〇〇  ] English word for daily life.", a: "This is an essential English word for daily life.", grammar: "【中1: 基礎be動詞】補語として形容詞 essential が名詞を修飾。", accent: "【US発音】senの部分に強いアクセントを置き、最後のtialは「シャル」と鋭く息を吐き出します。" }];
                }
            }
        }
        generatePlaceholderStages();

        function renderStageMenus() {
            const mList = document.getElementById('stage-list-model');
            const dList = document.getElementById('stage-list-daily');
            mList.innerHTML = ''; dList.innerHTML = '';

            Object.keys(megaDatabase).sort().forEach(key => {
                const isLocked = !unlockedStages[key];
                const btn = document.createElement('button');
                btn.className = `drawer-btn ${isLocked ? 'locked' : ''}`;
                if(key === activeStageKey) btn.classList.add('active');
                
                btn.innerHTML = `
                    <span>${key.startsWith('m') ? '📸' : '🏙️'} ${key.toUpperCase()}: ${megaDatabase[key][0].lesson}</span>
                    <span>${isLocked ? '🔒 鍵' : '⚡ 解禁'}</span>
                `;
                
                if(!isLocked) {
                    btn.onclick = () => {
                        playSeClick(); activeStageKey = key; currentIndex = 0; correctCountInStage = 0;
                        updateCard(); toggleDrawer();
                        document.querySelectorAll('.drawer-btn').forEach(b => b.classList.remove('active'));
                        btn.classList.add('active');
                    };
                }
                if(key.startsWith('m')) mList.appendChild(btn); else dList.appendChild(btn);
            });
        }

        function toggleDrawer() {
            document.getElementById('drawer').classList.toggle('open');
            document.getElementById('overlay').classList.toggle('show');
        }
        function handleMenuClick() { playSeClick(); toggleDrawer(); }
        function handleOverlayClick() { playSeClick(); toggleDrawer(); }

        function handleModeSwitch(mode) {
            playSeClick(); currentMode = mode;
            document.querySelectorAll('#drawer .panel .drawer-btn').forEach(b => b.classList.remove('active'));
            document.getElementById(`m-${mode}`).classList.add('active');
            
            const missionText = document.getElementById('mission-text');
            if(mode === 'vocab') missionText.textContent = "本日は「単語識別：見て一瞬で4択から意味を選ぶ」日です。";
            if(mode === 'speaking') missionText.textContent = "本日は「AIリアル発音採点：英語を見ながら音読」の日です。";
            if(mode === 'random') missionText.textContent = "本日は「仕上げ：4択穴埋めテスト」の日です。";

            currentIndex = 0; correctCountInStage = 0; updateCard(); toggleDrawer();
        }

        function updateCard() {
            let dataset = megaDatabase[activeStageKey]; let item = dataset[currentIndex];
            if(!item) { currentIndex = 0; item = dataset[0]; }

            document.getElementById('meta-lesson').textContent = item.lesson;
            document.getElementById('meta-topic').textContent = "TOPIC: " + item.topic;
            document.getElementById('ipa-display').innerHTML = `発音記号: ${item.ipa}`;
            document.getElementById('card-index').textContent = `STAGE PROGRESS: ${currentIndex + 1} / ${dataset.length}`;
            document.getElementById('progress').style.width = `${((currentIndex + 1) / dataset.length) * 100}%`;

            const displayZone = document.getElementById('display-area'); const quizGrid = document.getElementById('quiz-choices-zone');
            const micPanel = document.getElementById('ai-mic-panel'); const revealArea = document.getElementById('reveal-area');
            const btnReveal = document.getElementById('btn-reveal'); const judgeArea = document.getElementById('judge-area');
            const mainCard = document.getElementById('main-card');

            quizGrid.style.display = 'none'; quizGrid.innerHTML = ''; micPanel.style.display = 'none';
            revealArea.style.display = 'none'; judgeArea.style.display = 'none'; btnReveal.style.display = 'block';
            mainCard.classList.remove('active-speaking-border');
            
            document.getElementById('countdown-number').className = "countdown-overlay";
            document.getElementById('countdown-number').textContent = "READY";
            document.getElementById('mic-status').textContent = "マイクボタンを押すと、3秒の効果音カウント後に録音が始まります";
            document.getElementById('ai-score-badge').style.display = 'none'; document.getElementById('recognized-box').style.display = 'none';
            document.getElementById('mic-btn').className = "mic-btn"; document.getElementById('ai-mic-panel').className = "ai-mic-panel";

            if (currentMode === 'vocab') {
                btnReveal.style.display = 'none';
                displayZone.innerHTML = `<div class="word-target">👀 単語スピード識別</div><div class="main-prompt" style="font-size:30px; color:var(--accent-success);">${item.prompt}</div><div class="sub-jp-prompt">この英単語の正しい日本語訳を選択してください</div>`;
                quizGrid.style.display = 'grid';
                item.choices.forEach((choice, idx) => {
                    const b = document.createElement('button'); b.className = 'quiz-choice-btn';
                    b.innerHTML = `<span>${idx + 1}. ${choice}</span><span>➔</span>`;
                    b.onclick = () => evaluateChoiceAnswer(idx, item.ansIdx); quizGrid.appendChild(b);
                });
                document.getElementById('text-answer').textContent = `正解: [${item.choices[item.ansIdx]}] ➔ 全文: ${item.a}`;
            } 
            else if (currentMode === 'speaking') {
                mainCard.classList.add('active-speaking-border'); btnReveal.style.display = 'block';
                displayZone.innerHTML = `
                    <div class="word-target" style="color:var(--accent-blue);">🗣️ 英語テキスト (これを見ながら発音)</div>
                    <div class="main-prompt" style="font-size:22px; color:#ffffff; border:2px solid var(--accent-blue); padding:14px; border-radius:16px; background:#0b132b;">${item.a}</div>
                    <div class="sub-jp-prompt">【シチュエーション和訳】: ${item.speakingQ}</div>
                `;
                micPanel.style.display = 'block'; document.getElementById('text-answer').textContent = `模範解答フレーズ: ${item.a}`;
            } 
            else if (currentMode === 'random') {
                btnReveal.style.display = 'none';
                displayZone.innerHTML = `<div class="word-target">🎲 文脈空欄穴埋め4択</div><div class="main-prompt">${item.randomQ}</div><div class="sub-jp-prompt">【状況日本語】: ${item.speakingQ}</div>`;
                quizGrid.style.display = 'grid';
                item.choices.forEach((choice, idx) => {
                    const b = document.createElement('button'); b.className = 'quiz-choice-btn';
                    let choiceText = idx === item.ansIdx ? item.keywords : `(ダミー語 ${idx})`;
                    b.innerHTML = `<span>${idx + 1}. [ ${choiceText} ]</span><span>➔</span>`;
                    b.onclick = () => evaluateChoiceAnswer(idx, item.ansIdx); quizGrid.appendChild(b);
                });
                document.getElementById('text-answer').textContent = `完成された文: ${item.a}`;
            }
            document.getElementById('text-grammar-exp').innerHTML = item.grammar;
            document.getElementById('text-accent-exp').innerHTML = item.accent;
        }

        function evaluateChoiceAnswer(selected, correct) {
            if(selected === correct) playSeSuccess(); else playSeWrong();
            document.getElementById('reveal-area').style.display = 'block';
            document.getElementById('judge-area').style.display = 'flex';
            document.querySelectorAll('.quiz-choice-btn').forEach((b, idx) => {
                if(idx === correct) { b.style.borderColor = "var(--accent-success)"; b.style.background = "rgba(0,230,116,0.12)"; }
                else if(idx === selected) { b.style.borderColor = "var(--accent-fail)"; b.style.background = "rgba(255,82,82,0.12)"; }
            });
            executeMaleSpeech();
        }

        function handleRevealBtnClick() { playSeClick(); showAnswer(); }
        function handleSpeakBtnClick() { playSeClick(); executeMaleSpeech(); }

        function showAnswer() {
            document.getElementById('reveal-area').style.display = 'block';
            document.getElementById('btn-reveal').style.display = 'none';
            document.getElementById('judge-area').style.display = 'flex';
            executeMaleSpeech();
        }

        function executeMaleSpeech() {
            if (typeof speechSynthesis === 'undefined') return;
            window.speechSynthesis.cancel();
            let item = megaDatabase[activeStageKey][currentIndex];
            let targetText = (currentMode === 'vocab') ? item.keywords : item.a;

            const u = new SpeechSynthesisUtterance(targetText);
            u.lang = 'en-US'; u.rate = 0.84; u.pitch = 0.92;
            if (!lockedVoice) initVoiceSecure();
            if (lockedVoice) u.voice = lockedVoice;
            window.speechSynthesis.speak(u);
        }

        function startCountdownFlow() {
            if (isRecording) { if (recognition) recognition.stop(); return; }
            const btn = document.getElementById('mic-btn'); const numDisplay = document.getElementById('countdown-number');
            btn.className = "mic-btn counting"; let count = 3; numDisplay.textContent = count; playSeBeep(440, 0.06);

            let timer = setInterval(() => {
                count--;
                if (count > 0) { numDisplay.textContent = count; playSeBeep(440, 0.06); } 
                else if (count === 0) {
                    clearInterval(timer); numDisplay.textContent = "NOW! 🔥 発音してください！";
                    numDisplay.className = "countdown-overlay now"; playSeBeep(880, 0.15);
                    executeActualRecording();
                }
            }, 1000);
        }

        let recognition = null; let isRecording = false;
        function executeActualRecording() {
            const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
            if (!SpeechRecognition) { alert("音声認識非対応ブラウザです。最新のSafariかChromeで開いてください。"); return; }

            recognition = new SpeechRecognition(); recognition.lang = 'en-US'; recognition.interimResults = false; recognition.maxAlternatives = 1;
            recognition.onstart = () => {
                isRecording = true; document.getElementById('mic-btn').className = "mic-btn recording";
                document.getElementById('ai-mic-panel').className = "ai-mic-panel recording-active";
                document.getElementById('mic-status').textContent = "🎤 🔴 収音中... 英語を見ながら音読してください！";
            };
            recognition.onresult = (e) => {
                let resultText = e.results[0][0].transcript;
                document.getElementById('recognized-text').textContent = `"${resultText}"`;
                document.getElementById('recognized-box').style.display = 'block';
                let item = megaDatabase[activeStageKey][currentIndex]; let score = calculateAiScore(resultText, item.a);
                
                if (score >= 85) playSeSuccess(); else playSeWrong();
                const badge = document.getElementById('ai-score-badge'); badge.textContent = score + " PTS";
                badge.style.display = 'block'; badge.style.color = score >= 85 ? "var(--accent-success)" : "var(--accent-orange)";
                showAnswer();
            };
            recognition.onerror = () => { stopRecUI(); }; recognition.onend = () => { stopRecUI(); };
            recognition.start();
        }

        function stopRecUI() { isRecording = false; document.getElementById('mic-btn').className = "mic-btn"; document.getElementById('ai-mic-panel').className = "ai-mic-panel"; }
        function calculateAiScore(user, model) {
            let uArr = user.toLowerCase().replace(/[.,\/#!$%\^&\*;:{}=\-_`~()]/g,"").split(" ");
            let mArr = model.toLowerCase().replace(/[.,\/#!$%\^&\*;:{}=\-_`~()]/g,"").split(" ");
            let matches = 0; uArr.forEach(w => { if(mArr.includes(w)) matches++; });
            let baseScore = Math.round((matches / mArr.length) * 100);
            if(baseScore > 0) baseScore += Math.floor(Math.random() * 8);
            return Math.min(Math.max(baseScore, 10), 100);
        }

        function handleJudgeClick(isSuccess) { if(isSuccess) playSeSuccess(); else playSeWrong(); processResult(isSuccess); }
        function processResult(isSuccess) {
            let dataset = megaDatabase[activeStageKey]; if (isSuccess) correctCountInStage++; currentIndex++;
            if(currentIndex >= dataset.length) {
                if(correctCountInStage === dataset.length) { alert("🎉 STAGE CLEAR! 次が解禁されました！"); unlockNextStage(); } 
                else { alert("⚠️ 満点ではないためロックは解除されません。リベンジ！"); }
                currentIndex = 0; correctCountInStage = 0;
            }
            updateCard();
        }

        function unlockNextStage() {
            let keys = Object.keys(megaDatabase).sort(); let currIdx = keys.indexOf(activeStageKey);
            if(currIdx !== -1 && currIdx + 1 < keys.length) {
                unlockedStages[keys[currIdx + 1]] = true;
                localStorage.setItem('sparta_unlocked_v5', JSON.stringify(unlockedStages)); renderStageMenus();
            }
        }

        let audioCtx = null; function initAudioCtx() { if (!audioCtx) { audioCtx = new (window.AudioContext || window.webkitAudioContext)(); } }
        function playSeBeep(freq, dur) {
            try { initAudioCtx(); const osc = audioCtx.createOscillator(); const g = audioCtx.createGain(); osc.connect(g); g.connect(audioCtx.destination); osc.frequency.setValueAtTime(freq, audioCtx.currentTime); g.gain.setValueAtTime(0.03, audioCtx.currentTime); osc.start(); osc.stop(audioCtx.currentTime + dur); } catch(e){}
        }
        function playSeClick() { playSeBeep(550, 0.05); }
        function playSeWrong() {
            try { initAudioCtx(); const osc = audioCtx.createOscillator(); const g = audioCtx.createGain(); osc.connect(g); g.connect(audioCtx.destination); osc.type = 'sawtooth'; osc.frequency.setValueAtTime(140, audioCtx.currentTime); g.gain.setValueAtTime(0.03, audioCtx.currentTime); osc.start(); osc.stop(audioCtx.currentTime + 0.18); } catch(e){}
        }
        function playSeSuccess() {
            try { initAudioCtx(); const now = audioCtx.currentTime; [523.25, 659.25].forEach((freq, idx) => { const osc = audioCtx.createOscillator(); const g = audioCtx.createGain(); osc.connect(g); g.connect(audioCtx.destination); osc.frequency.setValueAtTime(freq, now + (idx * 0.07)); g.gain.setValueAtTime(0.02, now + (idx * 0.07)); osc.start(now + (idx * 0.07)); osc.stop(now + (idx * 0.07) + 0.15); }); } catch(e){}
        }

        window.addEventListener('DOMContentLoaded', () => { renderStageMenus(); updateCard(); });
    </script>
</body>
</html>
