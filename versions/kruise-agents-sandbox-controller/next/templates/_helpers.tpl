{{/*
Expand the name of the chart.
*/}}
{{- define "sandbox-controller.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "sandbox-controller.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "sandbox-controller.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "sandbox-controller.labels" -}}
helm.sh/chart: {{ include "sandbox-controller.chart" . }}
{{ include "sandbox-controller.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "sandbox-controller.selectorLabels" -}}
app.kubernetes.io/name: {{ include "sandbox-controller.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
control-plane: {{ include "sandbox-controller.name" . }}
{{- end }}

{{- define "sandbox-api.selectorLabels" -}}
app.kubernetes.io/name: sandbox-api
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "sandbox-api.serviceAccountName" -}}
{{- default "sandbox-api" .Values.sandboxAPI.serviceAccount.name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "sandbox-controller.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "sandbox-controller.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Namespace name
*/}}
{{- define "sandbox-controller.namespace" -}}
{{- default .Values.namespace.name .Release.Namespace }}
{{- end }}

{{/*
Build a full image reference from registry, repository and tag.

Call with (dict "root" $ "repository" ... "tag" ... ["registry" ...]). An empty
registry falls back to the chart-wide image.registry, and an empty tag falls
back to the chart appVersion. A repository whose first path segment already
names a host keeps its own registry, so fully-qualified repositories still work.
*/}}
{{- define "sandbox-controller.image" -}}
{{- $registry := .registry | default .root.Values.image.registry -}}
{{- $tag := .tag | default .root.Chart.AppVersion -}}
{{- $host := first (splitList "/" .repository) -}}
{{- if or (contains "." $host) (contains ":" $host) -}}
{{- printf "%s:%s" .repository $tag -}}
{{- else -}}
{{- printf "%s/%s:%s" $registry .repository $tag -}}
{{- end -}}
{{- end }}
