# sbom-operator

> Catalogue all images of a Kubernetes cluster to multiple targets with Syft.

Learn more: [https://github.com/ckotzbauer/sbom-operator](https://github.com/ckotzbauer/sbom-operator)

## Installing the Chart

To install the chart with the release name `my-release`:

```bash
$ helm install my-release ckotzbauer/sbom-operator
```

The command deploys the sbom-operator operator on the Kubernetes cluster using the default configuration. The [configuration](#configuration) section lists the parameters that can be configured during installation.

## Uninstalling the Chart

To uninstall/delete the `my-release` deployment:

```bash
$ helm delete my-release
```

The command removes all the Kubernetes components associated with the chart and deletes the release.

## Configuration

The following table lists the configurable parameters of the sbom-operator chart and their default values.

| Parameter               | Description                              | Default                            |
| ----------------------- | ---------------------------------------- | ---------------------------------- |
| `image.repository`      | container image repository               | `ghcr.io/ckotzbauer/sbom-operator` |
| `image.tag`                        | container image tag                                                       | `0.51.1`                                    |
| `image.pullPolicy`      | container image pull policy              | `IfNotPresent`                     |
| `image.pullSecrets`     | image pull-secrets                       | `[]`                               |
| `args`                  | argument object for cli-args             | `{}`                               |
| `envVars`               | environment variables                    | `{}`                               |
| `nodeSelector`          | node labels for pod assignment           | `{}`                               |
| `tolerations`           | node tolerations for pod assignment      | `[]`                               |
| `affinity`              | node affinity for pod assignment         | `{}`                               |
| `podAnnotations`        | annotations to add to each pod           | `{}`                               |
| `priorityClassName`     | priority class name for the pod          | `""`                               |
| `resources`             | pod resource requests & limits           | See [values.yaml](values.yaml)     |
| `podSecurityContext`    | pod securityContext                      | See [values.yaml](values.yaml)     |
| `securityContext`       | container securityContext                | See [values.yaml](values.yaml)     |
| `serviceAccount.create` | Should we create a ServiceAccount        | `true`                             |
| `serviceAccount.name`   | Name of the ServiceAccount to use        | null                               |
| `jobImageMode`          | Whether or not a job-image is used.      | `false`                            |
| `rbac.create`           | Create the RBAC resources                | `true`                             |
| `rbac.scope`            | `cluster` or `namespaced` (see below)    | `cluster`                          |
| `rbac.namespaces`       | Namespaces for `rbac.scope=namespaced`   | `[]`                               |
| `extraVolumes`          | Extra volumes (needed for GithubApp PK). | `[]`                               |
| `extraVolumeMounts`     | Extra volume mounts                      | `[]`                               |

## Restricting permissions to specific namespaces

By default a `ClusterRole` gives the operator access to pods and secrets in all namespaces. If you may only
use certain namespaces, switch to `namespaced` scope (requires an sbom-operator version with the `--namespaces` option):

```yaml
args:
  targets: dtrack
rbac:
  scope: namespaced
  namespaces:
    - team-a
    - team-b
```

This renders a `Role` and `RoleBinding` in each listed namespace (pods `get/list/watch/update`, secrets `get`,
replicasets `get`; plus `jobs`/`secrets` create/delete with `jobImageMode`) and passes `--namespaces=team-a,team-b`
to the operator, which then watches only these namespaces (one informer per namespace). **No cluster-wide permission is
needed**, the namespaces API is not called. Works in informer and cron mode.

Requirements and limits:

- `args.namespace-label-selector` can not be combined with `namespaced` (the chart fails the rendering).
- The `configmap` target is not supported (it lists ConfigMaps cluster-wide).
- Add the release namespace to `rbac.namespaces` if you use `fallback-pull-secret`.
- Set `rbac.create=false` to manage Roles and Bindings yourself and set `args.namespaces` manually.

Specify each parameter using the `--set key=value[,key=value]` argument to `helm install`. For example,

```bash
$ helm install my-release \
    --set key_1=value_1,key_2=value_2 \
    ckotzbauer/sbom-operator
```

Alternatively, a YAML file that specifies the values for the parameters can be provided while installing the chart. For example,

```bash
# example for staging
$ helm install my-release -f values.yaml ckotzbauer/sbom-operator
```

> **Tip**: You can use the default [values.yaml](values.yaml)
