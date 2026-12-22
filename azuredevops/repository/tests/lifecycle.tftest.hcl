mock_provider "azuredevops" {
  mock_data "azuredevops_project" {
    defaults = { id = "00000000-0000-0000-0000-000000000001" }
  }
  mock_resource "azuredevops_git_repository" {
    defaults = { id = "00000000-0000-0000-0000-000000000002" }
  }
}

variables {
  name           = "test"
  project_name   = "test"
  default_branch = "main"
  branches       = { develop = { based_on = "main" } }
}

run "create" {
  command   = apply
  state_key = "lifecycle"
}

run "different_source" {
  command   = plan
  state_key = "lifecycle"
  variables {
    branches = { develop = { based_on = "v1.0.0" } }
    import   = { source_repo_url = "https://example.com/repo.git" }
  }
  assert {
    condition = (
      azuredevops_git_repository.this.initialization[0].init_type == "Clean" &&
      azuredevops_git_repository_branch.this["develop"].ref_branch == "main" &&
      azuredevops_git_repository_branch.this["develop"].ref_tag == null
    )
    error_message = "Existing resources must retain their creation fields."
  }
}

run "different_commit_source" {
  command   = plan
  state_key = "lifecycle"
  variables {
    branches = { develop = { based_on = "0123456789abcdef0123456789abcdef01234567" } }
  }
  assert {
    condition = (
      azuredevops_git_repository_branch.this["develop"].ref_branch == "main" &&
      azuredevops_git_repository_branch.this["develop"].ref_commit_id == null
    )
    error_message = "Changing a branch's creation commit must not replace the existing branch."
  }
}

run "replace_repository" {
  command   = plan
  state_key = "lifecycle"
  plan_options {
    replace = [azuredevops_git_repository.this]
  }
}

run "replace_branch" {
  command   = plan
  state_key = "lifecycle"
  plan_options {
    replace = [azuredevops_git_repository_branch.this["develop"]]
  }
}
