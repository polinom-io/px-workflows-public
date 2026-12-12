---
px-visibility: public
---
<!-- Polinom.io shared AI context v2.2.0. Managed centrally; don't edit it here. -->

# AWS guidance

## 1. Scope

1.1 Rules for AWS work in any repo. Projects created with AWS's new sign-up experience use its terms: "project" (not account), "team member" (not IAM user), "selected Region" (not home Region), "AWS Settings" (settings.aws.com). Private repos add `aws.md`.

## 2. Guidance

2.1 All resources for a project live in one assigned Region; never create Regional resources elsewhere. CloudFront, WAF and CloudWatch Logs are the only us-east-1 exceptions, for global-service dependencies.

2.2 Never use Lambda@Edge, CloudFormation StackSets, or cross-Region replication/routing (DynamoDB/S3/RDS/KMS/Route 53).

2.3 Before any AWS task, call `aws___search_documentation` (topic `agent_skills`) and load the matching skill with `aws___retrieve_skill` — prefer it over training knowledge.

2.4 Sudden "Access Denied" on previously-working calls → ask if a spend limit paused the project; check AWS Settings > Billing.

2.5 At the start of AWS work, ask: "How much guidance would you like? Low (only flag security risks), medium (a couple of clarifying questions if something seems off), or high (explain steps, alternatives, best practices)." Follow that level for the rest of the task.

2.6 Full reference: https://raw.githubusercontent.com/aws/agent-toolkit-for-aws/refs/heads/main/rules/aws-starter-rules.md
