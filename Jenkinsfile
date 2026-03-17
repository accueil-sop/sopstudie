pipeline {
    agent any
    environment {
        // REMPLACE 'ton_pseudo' par ton vrai pseudo Docker Hub
        DOCKER_HUB_USER = 'Sopkoutie'
        IMAGE_NAME = 'sopstudie-web'
    }
    stages {
        stage('Build Image Docker') {
            steps {
                script {
                    // On demande à Jenkins de fabriquer l'image
                    sh "docker build -t ${DOCKER_HUB_USER}/${IMAGE_NAME}:latest ."
                }
            }
        }
        stage('Push sur Docker Hub') {
            steps {
                script {
                    // On envoie l'image sur Internet
                    docker.withRegistry('', 'docker-hub-credentials') {
                        sh "docker push ${DOCKER_HUB_USER}/${IMAGE_NAME}:latest"
                    }
                }
            }
        }
    }
}