{{- define "helm-tiny.serviceName" -}}
{{- .Values.service.name | default .Release.Name -}}
{{- end -}}
