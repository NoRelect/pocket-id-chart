{{/*
Expand the name of the chart.
*/}}
{{- define "pocket-id.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "pocket-id.fullname" -}}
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
{{- define "pocket-id.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "pocket-id.labels" -}}
helm.sh/chart: {{ include "pocket-id.chart" . }}
{{ include "pocket-id.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "pocket-id.selectorLabels" -}}
app.kubernetes.io/name: {{ include "pocket-id.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "pocket-id.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "pocket-id.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Name of the Secret that holds sensitive values.
Uses an existing secret when specified, otherwise the release-scoped name.
*/}}
{{- define "pocket-id.secretName" -}}
{{- .Values.secret.existingSecret | default (include "pocket-id.fullname" .) }}
{{- end }}

{{/*
Full image reference.
*/}}
{{- define "pocket-id.image" -}}
{{- printf "%s:%s" .Values.image.repository (.Values.image.tag | default .Chart.AppVersion) }}
{{- end }}

{{/*
Container environment variable that is omitted when its value is null or empty.
false and 0 count as set. Expects a list of name and value.
*/}}
{{- define "pocket-id.optionalEnv" -}}
{{- $value := index . 1 }}
{{- if not (or (kindIs "invalid" $value) (eq (toString $value) "")) }}
            - name: {{ index . 0 }}
              value: {{ $value | quote }}
{{- end }}
{{- end }}

{{/*
Reject values that were removed for Pocket ID v3, instead of silently ignoring them.
This also catches --reuse-values, which would carry over the old chart defaults.
*/}}
{{- define "pocket-id.validateValues" -}}
{{- $hint := "See the upgrade notes in the README. If you did not set it yourself, upgrade without --reuse-values." }}
{{- if hasKey .Values.config "emailVerificationEnabled" }}
{{- fail (printf "config.emailVerificationEnabled was removed, use config.emailVerification (disabled, optional or required). %s" $hint) }}
{{- end }}
{{- range list "accentColor" "disableAnimations" }}
{{- if hasKey $.Values.config . }}
{{- fail (printf "config.%s was removed, Pocket ID v3 no longer supports it. %s" . $hint) }}
{{- end }}
{{- end }}
{{- if hasKey .Values.image "distroless" }}
{{- fail (printf "image.distroless was removed, the default image is distroless now. For a shell, set image.tag to a -debian tag. %s" $hint) }}
{{- end }}
{{- end }}
