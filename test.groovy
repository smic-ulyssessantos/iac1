def call(Map pipelineParams) {
  echo "gitbranch      : ${pipelineParams.gitbranch}"
  echo "aws_account    : ${pipelineParams.aws_account}"

  if ( pipelineParams.gitbranch == 'main' ) {
    environment = "prod"
    snyk_sev    = "medium"
  } else if (pipelineParams.gitbranch == 'staging') {
    environment = "staging"
    snyk_sev    = "medium"
  } else { //devops
    environment = "devops"
    snyk_sev    = "medium"
  }

  pipeline {
    //agent { label "master" }
    agent { label 'terraform-agent-AL2-x86' } //migrating to AL2
    options { disableConcurrentBuilds() }

    environment {
      aws_account = "${pipelineParams.aws_account}"
      scannerHome = tool 'SonarQubeScanner'
      SONAR_GITBRANCH_IDENTIFIER = "-${pipelineParams.gitbranch}"
      repo_name = sh(script: "echo ${env.JOB_NAME} | cut -d/ -f3", returnStdout: true).trim()
      author_name = sh(script: "git log -n 1 ${env.GIT_COMMIT} --format=%aN", returnStdout: true).trim()
      codedeploy_app = "neo-website-codedeploy-app-${environment}"
      codedeploy_deploygroup = "neo-website-codedeploy-group-${environment}"
      s3_bucket = "neo-website-codedeploy-bucket-${environment}"
      artifact = "neo-website-artifact.zip"
      aws_region = "ap-southeast-1"
      teams_hook = "https://smworkplace.webhook.office.com/webhookb2/c16effbf-ed6d-41e7-82d3-e4651067752d@1a1a67eb-5da7-42ef-be5a-aaf4d846a565/IncomingWebhook/d645543be9414664886980bf6dc49a36/68e89552-e815-41ba-a49a-579c7d3ee7c7/V2kEGPEPPHuJLoPPs-URCMLApbQnf6cup831Tusn2bQr41"
    }

    stages {

        stage("Build") {
          steps {
            office365ConnectorSend message: "Build #${env.BUILD_NUMBER} committed by ${env.author_name}", status:"STARTED", webhookUrl:"${teams_hook}", color:"#000080"
            script {
                echo "Zipping the release to ${artifact}"
                sh  '''
                chmod +x scripts/*.sh
                zip -r "${artifact}" * -x "./Jenkinsfile" "./sonar-project.properties"
                '''
            }
            echo "Uploading the release to S3 bucket ${s3_bucket}"
            withAWS(credentials: "${aws_account}", region: "${aws_region}") {
              echo 'Uploading to S3...'
              s3Upload(acl: 'Private', bucket: "${s3_bucket}", file: "${artifact}")
            }
            echo 'Build Complete'
          }
        }

        stage('Software Composition Analysis') {
            tools {
                nodejs 'nodejs-16-13-0'
                snyk 'snyk-v1.1298.1' //Stable version to use; Release date Jul 22, 2025
            }
            steps {
              echo 'Starting Analysis'
              snykSecurity(
                      organisation: 'smic-itss',
                      projectName: "neooffice-website-${pipelineParams.gitbranch}",
                      severity: "${snyk_sev}",
                      targetFile: '.',
                      snykInstallation: 'snyk-v1.1298.1',
                      snykTokenId: 'snyk',
                      additionalArguments: '--prune-repeated-subdependencies --fail-on=upgradable'
                        )
              script {
                findText alsoCheckConsoleOutput: true, regexp: 'Error result:', buildResult: 'FAILURE'
                if (currentBuild.result == 'FAILURE') {
                  error('Error on Snyk')
                } else {
                  echo 'Passed'
                }
              }
            }
        }

        stage('Static Application Security Testing') {
          agent { label "amazonlinux-nodejs18-AL2-x86" }
          steps {
              script {
              scannerHome = tool 'SonarQubeScanner'
              sh """#!/bin/bash
                  sed -i " 1 s/.*/&${SONAR_GITBRANCH_IDENTIFIER}/" sonar-project.properties
                  sed -i " 2 s/.*/&${SONAR_GITBRANCH_IDENTIFIER}/" sonar-project.properties
                  cat sonar-project.properties
              """
              } 

              withSonarQubeEnv('sonarqube') {
              echo "Running Code Quality Gate"
              sh "${scannerHome}/bin/sonar-scanner -X" 
              }

              timeout(time: 20, unit: 'MINUTES') { 
              waitForQualityGate abortPipeline: true 
              }

              echo 'Passed'
          }
        }
      
      // stage('Approval') {
      //     when { anyOf { branch 'main' } }
      //     steps {
      //       office365ConnectorSend message: "Pending Approval for Build #${env.BUILD_NUMBER} committed by ${env.author_name}", status:"AWAITING APPROVAL", webhookUrl:"${env.teams_hook}", color:"#000080"
      //       timeout(time: 30, unit: 'MINUTES') {
      //         input message: 'Do you approve deployment?'//, submitter: "jccatameo,scmc-menardmabunga,scmc-davidreamon"
      //       }
      //     }
		  // }

        stage('Deploy') {
          when { anyOf { branch 'main'; branch 'staging' } }
          steps {
              withAWS(credentials: "${aws_account}", region: "${aws_region}") {
                createDeployment(
                    applicationName: "${codedeploy_app}",
                    deploymentGroupName: "${codedeploy_deploygroup}",
                    s3Bucket: "${s3_bucket}",
                    s3Key: "${artifact}",
                    s3BundleType: 'zip',
                    fileExistsBehavior: "OVERWRITE",  // Explicitly enforce overwrite
                    waitForCompletion: true
                )
              }
          }
        }

    }

      post {
          always {
              cleanWs()
          }
          success {
              office365ConnectorSend message:"Build #${env.BUILD_NUMBER} committed by ${env.author_name}", status:"SUCCESS", webhookUrl:"${teams_hook}", color:"#008000"}
          failure {
              office365ConnectorSend message:"Build #${env.BUILD_NUMBER} committed by ${env.author_name}", status:"FAILED", webhookUrl:"${teams_hook}", color:"#FF0000"}
      }
  }
}
