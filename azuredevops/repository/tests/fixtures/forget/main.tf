terraform {
  required_providers {
    azuredevops = {
      source = "microsoft/azuredevops"
    }
  }
}

removed {
  from = azuredevops_git_repository.this
  lifecycle {
    destroy = false
  }
}

removed {
  from = azuredevops_git_repository_branch.this
  lifecycle {
    destroy = false
  }
}
