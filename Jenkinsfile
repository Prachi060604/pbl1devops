// ─────────────────────────────────────────────────────────────────────────────
// Jenkinsfile — CI/CD Pipeline
// Prerequisites in Jenkins:
//   • Credential ID "dockerhub-credentials" → Username+Password (Docker Hub)
//   • kubectl configured on the Jenkins agent (kubeconfig accessible)
//   • Docker installed on the Jenkins agent
// ─────────────────────────────────────────────────────────────────────────────

pipeline {

    agent any

    // ── Editable variables ────────────────────────────────────────────────────
    environment {
        DOCKER_IMAGE   = "your-dockerhub-username/cicd-demo-app"  // <── change this
        IMAGE_TAG      = "${BUILD_NUMBER}"                         // auto-increments
        REGISTRY_CREDS = "dockerhub-credentials"                  // Jenkins credential ID
    }

    stages {

        // ── Stage 1: Pull code from GitHub ────────────────────────────────────
        stage('Checkout') {
            steps {
                echo "Checking out source code..."
                checkout scm
                // 'scm' uses the repo URL configured in the Jenkins job
            }
        }

        // ── Stage 2: Build the Docker image ───────────────────────────────────
        stage('Build Docker Image') {
            steps {
                echo "Building Docker image: ${DOCKER_IMAGE}:${IMAGE_TAG}"
                sh """
                    docker build -t ${DOCKER_IMAGE}:${IMAGE_TAG} .
                    docker tag  ${DOCKER_IMAGE}:${IMAGE_TAG} ${DOCKER_IMAGE}:latest
                """
            }
        }

        // ── Stage 3: Push image to Docker Hub ─────────────────────────────────
        stage('Push to Docker Hub') {
            steps {
                echo "Pushing image to Docker Hub..."
                withCredentials([usernamePassword(
                    credentialsId: "${REGISTRY_CREDS}",
                    usernameVariable: 'DOCKER_USER',
                    passwordVariable: 'DOCKER_PASS'
                )]) {
                    sh """
                        echo "${DOCKER_PASS}" | docker login -u "${DOCKER_USER}" --password-stdin
                        docker push ${DOCKER_IMAGE}:${IMAGE_TAG}
                        docker push ${DOCKER_IMAGE}:latest
                    """
                }
            }
        }

        // ── Stage 4: Deploy to Kubernetes ─────────────────────────────────────
        stage('Deploy to Kubernetes') {
            steps {
                echo "Deploying to Kubernetes..."
                sh """
                    # Update the image tag in the deployment dynamically
                    sed -i 's|IMAGE_PLACEHOLDER|${DOCKER_IMAGE}:${IMAGE_TAG}|g' k8s/deployment.yaml

                    # Apply both manifests
                    kubectl apply -f k8s/deployment.yaml
                    kubectl apply -f k8s/service.yaml

                    # Wait until rollout is complete
                    kubectl rollout status deployment/cicd-demo-app --timeout=90s
                """
            }
        }
    }

    // ── Post-build notifications ───────────────────────────────────────────────
    post {
        success {
            echo "Pipeline SUCCESS — app is live at NodeIP:30080"
        }
        failure {
            echo "Pipeline FAILED — check the stage logs above"
        }
        always {
            // Clean up local Docker images to save disk space on the agent
            sh "docker rmi ${DOCKER_IMAGE}:${IMAGE_TAG} || true"
        }
    }
}