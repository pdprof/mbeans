<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="ja">
<head>
    <meta charset="UTF-8">
    <title>POST TOOL</title>
    <style>
        body { font-family: Arial, sans-serif; }
        .request-bar { display: flex; gap: 5px; margin-bottom: 10px; }
        select, input[type="text"], button { padding: 1px; border: 1px solid #ccc; border-radius: 5px; font-size: 12px; }
        select { flex: 1; min-width: 100px; }
        input[type="text"] { flex: 6; }
        button { flex: 1; background-color: #378aff; color: white; border: none; cursor: pointer; font-weight: bold; }
        button:hover { background-color: #e05a2b; }
        .section { margin-bottom: 20px; }
        label { font-weight: bold; display: block; margin-bottom: 5px; }
        textarea { width: 100%; height: 350px; padding: 10px; border: 1px solid #ccc; border-radius: 4px; font-family: monospace; box-sizing: border-box; }
        .response-container { background: #272822; color: #f8f8f2; padding: 15px; border-radius: 4px; min-height: 100px; white-space: pre-wrap; font-family: monospace; overflow-x: auto; }
        /* cURL表示用の少し色を変えたコンテナ */
        .curl-container { background: #1e1e1e; color: #ced4da; border-left: 4px solid #378aff; }
        .status-badge { display: inline-block; padding: 5px 10px; border-radius: 4px; font-weight: bold; margin-bottom: 10px; }
        .status-success { background-color: #28a745; color: white; }
        .status-error { background-color: #dc3545; color: white; }
    </style>
</head>
<body>

<div class="request-bar">
    <select id="method">
        <option value="GET">GET</option>
        <option value="POST">POST</option>
    </select>
    <input type="text" id="url" placeholder="/IBMJMXConnectorREST/mbeans" value="/IBMJMXConnectorREST/mbeans">
    <button onclick="sendRequest()">SEND</button>
</div>

<div class="section">
    <label for="requestBody">Request Body (JSON):</label>
    <textarea id="requestBody" placeholder='{...}'>{
  "params":[ 
      {  
        "value" : "\${server.output.dir}/server.xml", 
        "type" : "java.lang.String" 
      }, 
      {  
        "value" : "true", 
        "type" : "java.lang.Boolean" 
      }, 
      {  
        "value" : "abc", 
        "type" : "java.lang.String" 
      } 
   ], 
  "signature":[ 
      "java.lang.String", 
      "boolean", 
      "java.lang.String" 
   ] 
}</textarea>
</div>

<hr>

<div class="section">
    <label>Equivalent cURL Command:</label>
    <div id="curlOutput" class="response-container curl-container">cURL command will be displayed here.

Set environment variables before using cURL command.

export ADMIN=wsadmin:passw0rd
export SERVER_URL=<span id="currentServerUrl">https://localhost:9443</span>
    </div>
</div>

<div class="section">
    <label>Response:</label>
    <div id="statusArea"></div>
    <div id="responseOutput" class="response-container">Response will be displayed here.</div>
</div>

<script>
    async function sendRequest() {
        const targetUrl = document.getElementById('url').value;
        const method = document.getElementById('method').value;
        const bodyContent = document.getElementById('requestBody').value;
        const responseOutput = document.getElementById('responseOutput');
        const statusArea = document.getElementById('statusArea');
        const curlOutput = document.getElementById('curlOutput');

        if (!targetUrl) {
            alert('Input URL。');
            return;
        }

        // --- 【追加】cURLコマンドの生成ロジック ---
        // 相対パス（/で始まる場合）は現在のホスト名を付与して絶対URLにする
        let absoluteUrl = targetUrl;
        if (targetUrl.startsWith('/')) {
            absoluteUrl = "$SERVER_URL" + targetUrl;
        }

        // cURLのベースを組み立て
        //let curlCmd = '# export ADMIN=wsadmin; export SERVER_URL=https://localhost:9443\n\n' 
        let curlCmd = ''
        curlCmd += 'curl -u $ADMIN -k -X "' + method + '" \\\n  -H "Content-Type: application/json"';
        
        // GET以外でBodyが存在する場合、-d 引数を追加
        if (method !== 'GET' && bodyContent.trim()) {
            // シングルクォートをエスケープし、改行を整える（Linux/Mac環境用）
            const escapedBody = bodyContent.replace(/'/g, "'\\''");
            curlCmd += " \\\n  -d '" + escapedBody +"'";
        }

        curlCmd +=  '  \\\n  ' + absoluteUrl;

        // 画面にcURLを表示
        curlOutput.textContent = curlCmd;
        // ----------------------------------------

        responseOutput.textContent = 'Sending request...';
        statusArea.innerHTML = '';

        // プロキシサーブレットへのリクエスト用データ(JSON)
        const proxyPayload = {
            url: targetUrl,
            method: method,
            body: bodyContent
        };

        try {
            // 自サーバーのサーブレット（/api-proxy）に対してPOSTで送信
            const response = await fetch('${pageContext.request.contextPath}/api-proxy', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(proxyPayload)
            });
            
            // サーブレットから返ってきたステータスコード等を表示
            const statusClass = response.ok ? 'status-success' : 'status-error';
            statusArea.innerHTML = `<span class="status-badge ${statusClass}">Status: ${response.status} ${response.statusText}</span>`;

            // レスポンスの解析
            const contentType = response.headers.get('content-type');
            let data;
            if (contentType && contentType.includes('application/json')) {
                const json = await response.json();
                data = JSON.stringify(json, null, 4);
            } else {
                data = await response.text();
            }

            responseOutput.textContent = data;

        } catch (error) {
            statusArea.innerHTML = `<span class="status-badge status-error">Error</span>`;
            responseOutput.textContent = `プロキシサーバーとの通信に失敗しました。\n原因: ${error.message}`;
        }
    }

    window.addEventListener('DOMContentLoaded', () => {
        // 現在の「プロトコル + ホスト名 + ポート番号」を取得
        const currentOrigin = window.location.origin;
        
        // span要素をピンポイントで取得して中身を書き換え
        const serverUrlSpan = document.getElementById('currentServerUrl');
        if (serverUrlSpan) {
            serverUrlSpan.textContent = currentOrigin;
        }
    });
</script>

</body>
</html>