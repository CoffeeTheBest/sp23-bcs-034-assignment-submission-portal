# Assignment Submission Portal - Jenkins CI

**Student registration:** SP23-BCS-034  
**Course:** DevOps for Cloud Computing (CSC418)

This project reuses the existing Express/Node.js Assignment Submission Portal. Jenkins runs
automated tests in a Docker agent and sends the actual Jest JSON results to a local Flask-style
Node HTTP receiver.

## Project structure

- `src/` - Express application and validation logic
- `tests/submission.test.js` - Automated submission tests
- `receiver/server.js` - Local report receiver on `0.0.0.0:5001`
- `scripts/format-report.js` - Converts Jest results to JSON and sends it to Jenkins receiver
- `Jenkinsfile` - Jenkins declarative pipeline
- `docker-compose.yml` - Jenkins controller and agent containers
- `jenkins/agent.Dockerfile` - Jenkins SSH agent image with Git and Node.js 20

## Run the application

```bash
npm ci
npm start
```

Open `http://localhost:3000`.

## Run tests

```bash
npm test
node scripts/format-report.js
```

The test report is written to `test-report.json`; raw Jest output is in `test-results.json`.

## Start the local report receiver

Run this on the host, outside Docker:

```bash
npm run receiver
```

- Receiver: `http://localhost:5001/report`

## Assignment report

- PDF: [`DevOps_Assignment_3_SP23_BCS_034_Report.pdf`](./DevOps_Assignment_3_SP23_BCS_034_Report.pdf)
- Editable DOCX: [`DevOps_Assignment_3_SP23_BCS_034_Report.docx`](./DevOps_Assignment_3_SP23_BCS_034_Report.docx)
- Dashboard: `http://localhost:5001/`
- Health: `http://localhost:5001/health`

Keep the receiver running during every Jenkins build.

## Jenkins resources

| Resource | Name |
|---|---|
| Controller container | `sp23-bcs-034-jenkins-controller` |
| Agent container | `sp23-bcs-034-jenkins-agent` |
| Agent node | `sp23-bcs-034-linux` |
| Agent label | `sp23-bcs-034-linux` |
| Pipeline job | `sp23-bcs-034-assignment-pipeline` |
| Controller volume | `sp23-bcs-034-jenkins-home` |
| Agent workspace volume | `sp23-bcs-034-agent-workspace` |
| Docker network | `sp23-bcs-034-jenkins-network` |

## Generate the agent SSH key

```bash
mkdir -p ~/.ssh/jenkins
ssh-keygen -t ed25519 -f ~/.ssh/jenkins/sp23-bcs-034-agent -N ""
export JENKINS_AGENT_SSH_PUBKEY="$(cat ~/.ssh/jenkins/sp23-bcs-034-agent.pub)"
```

The public key is passed to the agent container. The private key is stored as a Jenkins SSH
credential.

## Start Controller and Agent

```bash
docker compose up -d --build
docker compose ps
docker stats
```

The compose file applies CPU and memory limits and uses separate persistent volumes.

Get the first Jenkins Controller password:

```bash
docker exec sp23-bcs-034-jenkins-controller cat /var/jenkins_home/secrets/initialAdminPassword
```

Open `http://localhost:8080`, complete setup, and install suggested plugins plus the Git
plugin if it is not already installed.

## Add the Jenkins Agent

1. Open **Manage Jenkins > Nodes > New Node**.
2. Name it `sp23-bcs-034-linux`.
3. Select **Permanent Agent**.
4. Set remote root directory to `/home/jenkins/agent`.
5. Set labels to `sp23-bcs-034-linux`.
6. Set launch method to **Launch agents via SSH**.
7. Host: `agent`.
8. Add SSH credentials:
   - Username: `jenkins`
   - Private key: contents of `~/.ssh/jenkins/sp23-bcs-034-agent`
9. Set host key verification to **Known hosts file verification** or a suitable controlled option.
10. Save and launch. Confirm **one executor** and **Connected** status.

Set **Manage Jenkins > Nodes > Built-In Node > Configure > Number of executors: 0**.

## Create the pipeline

1. In GitHub, create or select the repository containing this project.
2. In Jenkins, create **Pipeline** job `sp23-bcs-034-assignment-pipeline`.
3. Configure the GitHub repository URL.
4. Set **Branch Specifier** to `*/main` or the repository's default branch.
5. Set **Pipeline Definition** to **Pipeline script from SCM**.
6. Set SCM to Git and Script Path to `Jenkinsfile`.
7. Enable SCM polling, for example `H/2 * * * *`, or configure a GitHub webhook.

The Jenkinsfile checkout stage gets the revision that triggered the build. Test failures are
captured, a JSON report is generated and archived, and the report is sent even for failed builds.
The pipeline fails after report generation and delivery so failed tests produce a FAILED build.

## Queue demonstration

1. Stop the agent:
   ```bash
   docker stop sp23-bcs-034-jenkins-agent
   ```
2. Trigger `sp23-bcs-034-assignment-pipeline`.
3. Confirm the build remains in the Jenkins queue.
4. Restart the agent:
   ```bash
   docker start sp23-bcs-034-jenkins-agent
   ```
5. Confirm Jenkins executes the queued build on `sp23-bcs-034-linux`.

## Passing, failing, and corrected build demonstration

1. Start the receiver.
2. Push the original working code and record a successful Jenkins build.
3. Deliberately alter `src/validator.js` so the registration-number check accepts a missing value.
4. Push it and record a FAILED build and failed JSON report.
5. Restore the validation and push it. Record a successful corrected build and updated report.
6. Archive screenshots of Jenkins history, console output, queue, Docker containers, agent node,
   agent workspace, Docker stats, and receiver dashboard/report.

## Evidence

Command outputs and live-state evidence are stored in [`evidence/`](./evidence/).

- Jenkins: `http://localhost:8080`
- Pipeline: `http://localhost:8080/job/sp23-bcs-034-assignment-pipeline/`
- Agent node: `http://localhost:8080/computer/sp23-bcs-034-linux/`
- Receiver: `http://localhost:5001/report`
