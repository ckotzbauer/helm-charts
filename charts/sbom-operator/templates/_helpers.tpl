{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "app.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app.name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "app.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "app.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "app.labels" -}}
helm.sh/chart: {{ include "app.chart" . }}
{{ include "app.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "app.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
    {{ default (include "app.fullname" .) .Values.serviceAccount.name }}
{{- else -}}
    {{ default "default" .Values.serviceAccount.name }}
{{- end -}}
{{- end -}}

{{/*
Validate the rbac values.
*/}}
{{- define "app.rbacValidate" -}}
{{- if not (has .Values.rbac.scope (list "cluster" "namespaced")) -}}
{{- fail "rbac.scope must be either 'cluster' or 'namespaced'" -}}
{{- end -}}
{{- if eq .Values.rbac.scope "namespaced" -}}
{{- if not .Values.rbac.namespaces -}}
{{- fail "rbac.namespaces must not be empty when rbac.scope is 'namespaced'" -}}
{{- end -}}
{{- if and .Values.args (hasKey .Values.args "namespace-label-selector") (index .Values.args "namespace-label-selector") -}}
{{- fail "args.namespace-label-selector can not be combined with rbac.scope 'namespaced' (the namespaces API is cluster-scoped); the chart passes --namespaces instead" -}}
{{- end -}}
{{- if include "app.configmapTarget" . -}}
{{- fail "the configmap target lists ConfigMaps cluster-wide and is not supported with rbac.scope 'namespaced'" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Renders "true" if the configmap target is enabled.
*/}}
{{- define "app.configmapTarget" -}}
{{- if and .Values.args (hasKey .Values.args "targets") .Values.args.targets (contains "configmap" (coalesce .Values.args.targets "git")) -}}true{{- end -}}
{{- end -}}

{{/*
Rules inside a single namespace (used by the Role for rbac.scope "namespaced").
*/}}
{{- define "app.namespacedRules" -}}
- apiGroups:
  - ""
  resources:
  - pods
  verbs:
  - get
  - list
  - watch
  - update
- apiGroups:
  - ""
  resources:
  - secrets
  verbs:
  - get
{{- if .Values.jobImageMode }}
  - create
  - delete
{{- end }}
- apiGroups:
  - "apps"
  resources:
  - "replicasets"
  verbs:
  - "get"
{{- if include "app.configmapTarget" . }}
- apiGroups:
  - ""
  resources:
  - configmaps
  verbs:
  - get
  - create
  - list
  - delete
{{- end }}
{{- if .Values.jobImageMode }}
- apiGroups:
  - batch
  resources:
  - jobs
  verbs:
  - get
  - create
  - delete
{{- end }}
{{- end -}}

{{/*
Value of the --namespaces argument for rbac.scope "namespaced".
*/}}
{{- define "app.namespacesArg" -}}
{{- join "," .Values.rbac.namespaces -}}
{{- end -}}
