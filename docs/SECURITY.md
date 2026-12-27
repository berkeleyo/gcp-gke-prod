---
# SECURITY

- **No secrets in git.** Use Secret Manager for runtime secrets; do not commit service-account keys.
- **CI isolation:** Pull requests and main pushes validate without GCP credentials, image pushes, or cloud changes.
- **Manual deployment:** Only `workflow_dispatch` from `main` may deploy, after explicit confirmation and approval by the protected `gcp-production` environment.
- **Deployment gate:** Keep the repository variable `GCP_DEPLOYMENT_ENABLED` unset until the environment has required reviewers and scoped Workload Identity Federation variables.
- **Workload Identity Federation:** Restrict the identity provider to this repository and `refs/heads/main`; use an environment-scoped service account with least-privilege Artifact Registry and GKE permissions.
- **Pod Security Standards:** baseline/restricted; avoid privileged Pods.
- **NetworkPolicy:** default deny, explicit egress allow-list.
- **Image supply chain:** build locally, scan dependencies, and sign before production (for example, with Cosign); enforce via admission policy.
- **Audit:** enable Audit Logs; review regularly.
- **Dependencies:** update frequently; pin base images.
- **Access:** use IAP/VPN for admin endpoints; MFA enforced via IdP.
