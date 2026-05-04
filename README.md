# CI/CD Pipeline: Jenkins → Docker → Kubernetes

## Prerequisites

| Tool | Purpose |
|------|---------|
| Jenkins (with Docker + Pipeline plugins) | CI server |
| Docker | Build & push images |
| Docker Hub account | Image registry |
| Kubernetes cluster (Minikube or any) | Run the app |
| kubectl (on Jenkins agent) | Apply K8s manifests |

---

## Setup steps

### 1. Fork / push this repo to GitHub

```bash
git init
git add .
git commit -m "initial commit"
git remote add origin https://github.com/YOUR_USERNAME/my-cicd-app.git
git push -u origin main
```

### 2. Add Docker Hub credentials in Jenkins

Jenkins → Manage Jenkins → Credentials → Global → Add Credential
- Kind: **Username with password**
- ID: `dockerhub-credentials`   ← must match the Jenkinsfile
- Username / Password: your Docker Hub login

### 3. Edit the Jenkinsfile

Open `Jenkinsfile` and replace:
```
DOCKER_IMAGE = "your-dockerhub-username/cicd-demo-app"
```
with your actual Docker Hub username.

### 4. Create the Jenkins pipeline job

1. New Item → Pipeline
2. Under *Pipeline*, choose **Pipeline script from SCM**
3. SCM: Git → paste your GitHub repo URL
4. Branch: `*/main`
5. Script Path: `Jenkinsfile`
6. Save → **Build Now**

### 5. Watch the stages run

Jenkins will:
1. **Checkout** — pull code from GitHub
2. **Build Docker Image** — `docker build`
3. **Push to Docker Hub** — `docker push`
4. **Deploy to Kubernetes** — `kubectl apply`

### 6. View the app in the browser

```bash
# Get your node IP (Minikube)
minikube ip

# Then open:
http://<NODE_IP>:30080
```

For a cloud cluster, use any node's external IP.

---

## How the Jenkinsfile works

```
IMAGE_PLACEHOLDER  ←  sed replaces this at runtime with  yourhub/app:BUILD_NUMBER
```

Every build produces a new versioned tag (`:1`, `:2`, etc.) so you can roll back with:
```bash
kubectl set image deployment/cicd-demo-app cicd-demo-app=yourhub/app:3
```

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| `docker: command not found` | Install Docker on the Jenkins agent |
| `kubectl: command not found` | Install kubectl; copy kubeconfig to Jenkins home |
| ImagePullBackOff | Check image name in deployment; ensure Docker Hub repo is public or add imagePullSecret |
| NodePort not reachable | Open port 30080 in firewall / security group |