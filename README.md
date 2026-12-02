# Focus Studio

**Open the study app: https://tateereynolds.github.io/Big-Cloud/**

Azure-hosted app: <https://focus-studio-tate-fscpb3dud3ara9bj.swedencentral-01.azurewebsites.net>

## Terraform course setup

The Terraform files in the **repository root** follow the
[Terraform Azure Web App guide](https://github.com/shellywaltersit/platform/blob/main/docs/terraform-azure-webapp-guide.md).
They create separate **dev** and **prod** environments using workspaces and
`environments/dev.tfvars` / `environments/prod.tfvars`.

Each environment includes a resource group, Linux hosting plan, web app,
Log Analytics workspace, Application Insights, and a private-by-default storage
account. Both optional databases are disabled. Names include the environment;
globally unique names also include a random suffix. Resource tags identify the
project and environment. A plan fails if the workspace and environment disagree.

**These course environments have not been deployed.** Dev uses Free F1 compute;
prod is configured for paid B1 compute with Always On. Storage and monitoring
can also incur charges. Creating the files and running the local checks below
does not deploy any Azure resources.

The guide's Node runtime is adapted to **Python 3.12** and `startup.txt` so these
environments can run this Flask study timer. The infrastructure and optional
database structure follow the guide.

### Check the code locally

Run these commands from the repository root, not the `infra` folder:

```sh
terraform fmt -check -recursive
terraform init
terraform validate
```

Install the HashiCorp Terraform extension in VS Code. The committed
`.vscode/settings.json` enables formatting on save. Commit both `.terraform.lock.hcl`
files, but keep state, plans, credentials, and other private `.tfvars` files out
of Git. Only the two non-secret course `.tfvars` files are explicitly included.

The `Check Terraform dev and prod` GitHub workflow also runs validation and eight
mocked tests. These tests check the workspace guard, free and paid compute
settings, and optional database connections without signing in to Azure or
deploying resources. To run them locally with Terraform 1.16.6:

```sh
terraform workspace select dev
terraform test -filter=tests/dev.tftest.hcl -var-file=environments/dev.tfvars
terraform workspace select prod
terraform test -filter=tests/prod.tftest.hcl -var-file=environments/prod.tfvars
```

Create each workspace with `terraform workspace new` if it does not exist yet.

### Plan a deployment when ready

Sign in with your Azure for Students account. Set `ARM_SUBSCRIPTION_ID` to its
subscription ID in your terminal; account IDs are not stored in the Terraform
files. Verify that `location` in both `.tfvars` files is currently allowed by
your subscription. The examples use Sweden Central, where the existing timer
was deployed.

```sh
az login
export ARM_SUBSCRIPTION_ID="your-student-subscription-id"
terraform workspace new dev
terraform plan -var-file=environments/dev.tfvars -out=dev.tfplan
```

If a workspace already exists, use `terraform workspace select dev` instead of
creating it. Review the plan before running `terraform apply dev.tfplan`.

To prepare prod, select or create the `prod` workspace and plan using
`environments/prod.tfvars`. This is a separate deployment with paid compute;
test dev before deploying prod.

### Deploy the timer code after creating an environment

Terraform creates hosting; the application files still need to be uploaded.
In the same workspace and repository-root terminal, package only the four
application files and deploy using the names Terraform outputs:

```sh
zip app.zip index.html azure_app.py startup.txt requirements.txt
az webapp deploy --resource-group "$(terraform output -raw resource_group_name)" --name "$(terraform output -raw web_app_name)" --src-path app.zip --type zip
terraform output -raw web_app_url
```

The existing GitHub Actions deployment still targets the original live timer;
it does not automatically deploy these new course environments.

### Teardown

When finished with a course environment, select its workspace and run
`terraform destroy -var-file=environments/dev.tfvars` (or the matching prod file).
Review the proposed deletions. Removing an enabled database also deletes its
data. The course resources have no `prevent_destroy` block, so normal teardown
works. Keep local state in a private location; use an access-controlled remote
backend before sharing Terraform administration with a team.

### Existing live timer

The original app remains managed separately by [infra/](infra/README.md), with
its own private state. Do not copy that state into the root or either course
workspace. Running the root configuration does not import the existing timer.

The website runs directly in your browser. You do not need Python, VS Code, or a terminal to use it.

## Start studying

1. Open the link above, preferably in Chrome or Edge.
2. Enter your subject and a small goal.
3. Optionally enable your camera and allow the camera prompt. Capture your screen viewing position, then your paper-notes position.
4. Start a study block. If camera estimates do not fit your work, choose **Manual: studying** or **Manual: distracted**.

Defaults: a 50-minute study block, 15-minute short break, and a 30-minute long break after four completed study blocks. In **Customize**, you can choose a 60-minute long break and adjust other durations. Pauses and breaks do not count as study time. Each new block waits for your click. Finishing early saves your time without advancing the break cycle.

## Your data

The journal, settings, and calibration are saved in **this browser on this device**. They are not uploaded to GitHub and do not automatically sync to another browser or device. Use **Export** to download your study history as CSV. Clearing browser data can erase saved progress. Private browsing or a full/blocked storage area can prevent saves; the app shows a warning and still lets you export the visible journal.

Refreshing restores a paused timer from its latest checkpoint. Closed-browser time is excluded. Sleeping/throttled intervals are marked unobserved and capped at the end of the study block. The journal displays up to 100 selected sessions; task summaries include all saved sessions in the chosen range.

## Camera estimates

Camera images are processed in your browser and are never recorded or uploaded. No microphone is requested. MediaPipe estimates iris position and head direction relative to your calibrated screen and notes views. A TensorFlow.js COCO-SSD model estimates visible phones. Its libraries/model files download from jsDelivr and Google when enabled.

These are attention estimates, not a measure of learning. Lighting, glasses, camera angle, and posture affect them. A visible unused phone can count as distracted, and a phone outside the camera view cannot be detected. Recalibrate after moving your laptop or notes. If your face is not visible while reading, use manual studying. Brief blinks/glances are smoothed. Uncertain views, multiple faces, camera-off time, hidden tabs, and computer sleep are unobserved. Tracking pauses during breaks; **Turn off** releases the camera.

Focus rate = focused / (focused + distracted); coverage = observed / all study time. Manual minutes are identified in the journal and CSV. A high focus rate with low coverage does not describe the whole block.

## Repository files

`index.html` contains the browser app, including its interface, timer, browser journal, and camera worker. `.nojekyll` lets GitHub Pages serve it directly. `azure_app.py`, `startup.txt`, and `requirements.txt` serve the same browser app on Azure. `app.py` and the launchers are from the earlier local edition.

To update the study interface, edit **index.html** at the top level of this repository. The existing deployment workflow publishes application changes to the original Azure app.
