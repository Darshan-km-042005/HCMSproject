pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build & Start Docker') {
            steps {
                script {
                    if (isUnix()) {
                        sh 'docker compose up -d --build'
                    } else {
                        bat 'docker compose up -d --build'
                    }
                }
            }
        }

        stage('Wait for App') {
            steps {
                script {
                    if (isUnix()) {
                        sh '''
                        for i in $(seq 1 30); do
                            if curl -fsS http://localhost:5000/login >/dev/null; then
                                exit 0
                            fi
                            sleep 2
                        done
                        echo "App did not become ready in time"
                        docker compose logs --tail=50
                        exit 1
                        '''
                    } else {
                        bat 'powershell -NoProfile -Command "$ready=$false; for($i=0;$i -lt 30;$i++){ try{ if((Invoke-WebRequest -Uri http://localhost:5000/login -UseBasicParsing -TimeoutSec 2).StatusCode -eq 200){ $ready=$true; break } }catch{}; Start-Sleep -Seconds 2 }; if(-not $ready){ docker compose logs --tail=50; exit 1 }"'
                    }
                }
            }
        }

        stage('Test & Reset Sample Data') {
            steps {
                script {
                    if (isUnix()) {
                        sh 'docker compose exec -T web python -m unittest tests.test_app'
                        sh 'docker compose exec -T web python init_db.py'
                    } else {
                        bat 'docker compose exec -T web python -m unittest tests.test_app'
                        bat 'docker compose exec -T web python init_db.py'
                    }
                }
            }
        }
    }

    post {
        failure {
            script {
                if (isUnix()) {
                    sh 'docker compose logs --tail=50 || true'
                } else {
                    bat 'docker compose logs --tail=50'
                }
            }
        }
    }
}
