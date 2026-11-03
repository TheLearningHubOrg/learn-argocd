# Input: a JSON array of rendered objects.
# Output: one line per object, in the order Argo CD applies them:
#   1. phase  PreSync, then Sync, then PostSync (hooks name their phase;
#             ordinary resources belong to Sync)
#   2. wave   argocd.argoproj.io/sync-wave, an integer, default 0
#   3. kind   a fixed kind order (Namespace first, Service before Deployment,
#             unknown kinds such as CRD instances last)
#   4. name   alphabetical
# A simplified model of the ordering in gitops-engine's sync tasks. Each wave
# must be applied and report Healthy before the next wave starts.

def phase_rank:
  {"PreSync": 0, "Sync": 1, "PostSync": 2}[.metadata.annotations["argocd.argoproj.io/hook"] // "Sync"] // 1;

def kind_rank:
  ["Namespace", "NetworkPolicy", "ResourceQuota", "LimitRange", "PodSecurityPolicy",
   "PodDisruptionBudget", "ServiceAccount", "Secret", "SecretList", "ConfigMap",
   "StorageClass", "PersistentVolume", "PersistentVolumeClaim", "CustomResourceDefinition",
   "ClusterRole", "ClusterRoleList", "ClusterRoleBinding", "ClusterRoleBindingList",
   "Role", "RoleList", "RoleBinding", "RoleBindingList", "Service", "DaemonSet", "Pod",
   "ReplicationController", "ReplicaSet", "Deployment", "HorizontalPodAutoscaler",
   "StatefulSet", "Job", "CronJob", "IngressClass", "Ingress", "APIService"] as $order
  | .kind as $k
  | ($order | index($k)) // ($order | length);

def wave: (.metadata.annotations["argocd.argoproj.io/sync-wave"] // "0") | tonumber;

def display_name:
  if .kind == "ConfigMap" then .metadata.name | sub("-[a-z0-9]{10}$"; "-<hash>") else .metadata.name end;

map({phase: (.metadata.annotations["argocd.argoproj.io/hook"] // "Sync"),
     p: phase_rank, w: wave, k: kind_rank, kind, name: display_name})
| sort_by(.p, .w, .k, .name)
| .[]
| "\(.phase) \(.w) \(.kind)/\(.name)"
