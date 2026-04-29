#!/bin/bash
cat > /tmp/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Terraform Challenge</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      min-height: 100vh;
      display: flex;
      align-items: center;
      justify-content: center;
      background: linear-gradient(135deg, #1a1a2e, #16213e, #0f3460);
      font-family: 'Segoe UI', sans-serif;
      color: #fff;
    }
    .card {
      background: rgba(255,255,255,0.05);
      border: 1px solid rgba(255,255,255,0.1);
      border-radius: 16px;
      padding: 48px 56px;
      text-align: center;
      backdrop-filter: blur(10px);
    }
    .badge {
      display: inline-block;
      background: linear-gradient(90deg, #7b2ff7, #f107a3);
      border-radius: 999px;
      padding: 6px 18px;
      font-size: 12px;
      letter-spacing: 1.5px;
      text-transform: uppercase;
      margin-bottom: 24px;
    }
    h1 {
      font-size: 2rem;
      font-weight: 700;
      margin-bottom: 12px;
      background: linear-gradient(90deg, #a78bfa, #f472b6);
      -webkit-background-clip: text;
      -webkit-text-fill-color: transparent;
    }
    p {
      font-size: 1rem;
      color: rgba(255,255,255,0.6);
      margin-bottom: 8px;
    }
    .cluster {
      margin-top: 24px;
      font-size: 0.8rem;
      color: rgba(255,255,255,0.3);
      letter-spacing: 1px;
    }
  </style>
</head>
<body>
  <div class="card">
    <div class="badge">30-Day Terraform Challenge</div>
    <h1>Hello from ${cluster_name}</h1>
    <p>Deployed with Terraform on AWS</p>
    <p>Auto Scaling Group · Application Load Balancer</p>
    <div class="cluster">cluster: ${cluster_name} &nbsp;|&nbsp; port: ${server_port}</div>
  </div>
</body>
</html>
EOF

cd /tmp
nohup python3 -m http.server ${server_port} &