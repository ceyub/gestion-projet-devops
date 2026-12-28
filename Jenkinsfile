pipeline {
    agent any

    environment {
        DOCKERHUB_USER = 'ayoub9876'   // <-- à remplacer
        IMAGE_TAG      = "${BUILD_NUMBER}"
    }

    triggers {
        pollSCM('H/5 * * * *')   // vérifie le dépôt Git toutes les 5 minutes
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {
        stage('Git') {
            steps { checkout scm }
        }

        stage('Maven Build & Tests') {
            steps {
                dir('backend') { sh 'mvn -B clean verify' }
            }
            post {
                always { junit allowEmptyResults: true, testResults: 'backend/target/surefire-reports/*.xml' }
            }
        }

        stage('Angular Build & Tests') {
            steps {
                dir('frontend') {
                    sh 'npm ci'
                    sh 'npx ng test --watch=false'
                    sh 'npm run build'
                }
            }
        }

        stage('SonarQube Backend') {
            steps {
                dir('backend') {
                    withSonarQubeEnv('SonarQube') {
                        sh 'mvn -B org.sonarsource.scanner.maven:sonar-maven-plugin:sonar -Dsonar.projectKey=gestionprojet-backend'
                    }
                }
            }
        }

        stage('Quality Gate Backend') {
            steps { script { verifierQualityGate() } }
        }

        stage('SonarQube Frontend') {
            when { expression { false } }
            steps {
                dir('frontend') {
                    withSonarQubeEnv('SonarQube') {
                        sh "${tool 'sonarqube'}/bin/sonar-scanner"
                    }
                }
            }
        }

        stage('Quality Gate Frontend') {
            when { expression { false } }
            steps { script { verifierQualityGate() } }
        }

        stage('Archive') {
            steps { archiveArtifacts artifacts: 'backend/target/*.jar', fingerprint: true }
        }

        stage('Docker Build & Push') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKER_USER', passwordVariable: 'DOCKER_PASS')]) {
                    sh '''
                        echo "$DOCKER_PASS" | docker login -u "$DOCKER_USER" --password-stdin
                        for app in backend frontend; do
                            image="$DOCKERHUB_USER/gestionprojet-$app"
                            docker build -t "$image:$IMAGE_TAG" -t "$image:latest" ./$app
                            docker push "$image:$IMAGE_TAG"
                            docker push "$image:latest"
                        done
                    '''
                }
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                withCredentials([file(credentialsId: 'kubeconfig', variable: 'KUBECONFIG')]) {
                    sh 'bash k8s/deploy.sh "$DOCKERHUB_USER" "$IMAGE_TAG"'
                }
            }
        }
    }

    post {
        always   { sh 'docker logout || true' }
        success  { echo 'Pipeline terminé avec succès.' }
        unstable { echo 'Pipeline instable : vérifier le Quality Gate ou les tests.' }
        failure  { echo 'Pipeline en échec : consulter la Console Output.' }
    }
}

// Attend la réponse de SonarQube (webhook) et marque le build instable si le seuil n'est pas atteint
def verifierQualityGate() {
    timeout(time: 5, unit: 'MINUTES') {
        def qg = waitForQualityGate()
        if (qg.status != 'OK') {
            echo "Quality Gate non validé : ${qg.status}"
            currentBuild.result = 'UNSTABLE'
        } else {
            echo "Quality Gate validé"
        }
    }
}
