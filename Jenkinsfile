pipeline {
    agent any

    environment {
        STUDENT_ID  = '2500028'
        SONAR_HOST  = 'http://host.docker.internal:9000'
        SONAR_TOKEN = 'sqa_581298b9b896846841475a36393e0fe864562470'
        PROJECT_KEY = 'FinPay_2500028'
        IMAGE_NAME  = 'finpay-img-2500028'
        CONTAINER   = 'finpay-app-2500028'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Validation') {
            steps {
                sh '''
                  test -f config/gateway.json
                  grep -q "service" config/gateway.json && cat config/gateway.json
                '''
            }
        }

        stage('SonarQube Security Scan') {
            steps {
                sh '''
                  if [ ! -d /tmp/sonar-scanner ]; then
                    curl -sSL -o /tmp/sonar-scanner.zip https://binaries.sonarsource.com/Distribution/sonar-scanner-cli/sonar-scanner-cli-6.2.1.4610-linux-x64.zip
                    unzip -q /tmp/sonar-scanner.zip -d /tmp
                    mv /tmp/sonar-scanner-6.2.1.4610-linux-x64 /tmp/sonar-scanner
                  fi
                  /tmp/sonar-scanner/bin/sonar-scanner \
                    -Dsonar.projectKey=${PROJECT_KEY} \
                    -Dsonar.sources=. \
                    -Dsonar.host.url=${SONAR_HOST} \
                    -Dsonar.token=${SONAR_TOKEN}
                '''
            }
        }

        stage('Quality Gate Enforcement') {
            steps {
                script {
                    sleep 10
                    def response = sh(
                        script: "curl -s -u ${SONAR_TOKEN}: '${SONAR_HOST}/api/qualitygates/project_status?projectKey=${PROJECT_KEY}'",
                        returnStdout: true
                    ).trim()
                    echo "Quality Gate Response: ${response}"
                    if (response.contains('"status":"ERROR"') || response.contains('"status":"FAILED"')) {
                        error "Quality Gate FAILED! Aborting pipeline."
                    }
                }
            }
        }

        stage('Docker Build & Deploy') {
            steps {
                sh '''
                  docker build -t ${IMAGE_NAME}:latest .
                  docker rm -f ${CONTAINER} || true
                  docker run -d --name ${CONTAINER} --restart unless-stopped -p 8082:80 ${IMAGE_NAME}:latest
                '''
            }
        }
    }
}