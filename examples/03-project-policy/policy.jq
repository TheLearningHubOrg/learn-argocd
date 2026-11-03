# Input: {"apps": [Application...], "projects": [AppProject...]}
# Output: one string per violation. Empty output means every app passes.
#
# The first four rules mirror what Argo CD itself enforces through the
# AppProject (it refuses to sync an app that breaks them). The rest are house
# rules this repo adds on top.

def glob_match($pattern; $value):
  ($value // "") | test("^" + ($pattern | gsub("\\."; "\\.") | gsub("\\*"; ".*")) + "$");

.projects as $projects
| .apps[]
| . as $app
| .metadata.name as $name
| ($projects | map(select(.metadata.name == $app.spec.project)) | first) as $proj
| (
    (if ($app.spec.project // "default") == "default"
       then "\($name): uses the default project, which allows any repo and any destination" else empty end),
    (if ($app.spec.project // "default") != "default" and $proj == null
       then "\($name): project \($app.spec.project) does not exist" else empty end),
    (if $proj != null and ([$proj.spec.sourceRepos[] | glob_match(.; $app.spec.source.repoURL)] | any | not)
       then "\($name): repo \($app.spec.source.repoURL) is not in the sourceRepos of project \($proj.metadata.name)" else empty end),
    (if $proj != null and ([$proj.spec.destinations[]
          | glob_match(.server // "*"; $app.spec.destination.server)
            and glob_match(.namespace // "*"; $app.spec.destination.namespace)] | any | not)
       then "\($name): destination \($app.spec.destination.namespace) is not allowed by project \($proj.metadata.name)" else empty end),
    (if (($app.metadata.finalizers // []) | index("resources-finalizer.argocd.argoproj.io")) == null
       then "\($name): missing resources-finalizer, deleting the app would orphan its resources" else empty end),
    (if ($app.spec.source.targetRevision // "HEAD") == "HEAD"
       then "\($name): targetRevision is HEAD; name a branch or tag" else empty end),
    (if ($app.spec.destination.namespace // "" | endswith("-prod")) and $app.spec.syncPolicy.automated != null
       then "\($name): prod must not sync automatically" else empty end),
    (if $app.metadata.namespace != "argocd"
       then "\($name): Applications live in the argocd namespace" else empty end)
  )
