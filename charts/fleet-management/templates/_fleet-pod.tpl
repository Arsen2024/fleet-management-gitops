{{- define "fleet-management.podTemplate" -}}
metadata:
  labels:
    app: {{ include "fleet-management.fullname" . }}
    {{- include "fleet-management.labels" . | nindent 4 }}
  annotations:
    {{- include "fleet-management.annotations" . | nindent 4 }}
spec:
  containers:
    - name: fleet-management
      image: "{{ .Values.images.fleet.repository }}:{{ .Values.images.fleet.tag }}"
      imagePullPolicy: {{ .Values.images.fleet.pullPolicy }}
      ports:
        - name: http
          containerPort: 8000
      env:
        - name: ENVIRONMENT
          valueFrom:
            configMapKeyRef:
              name: {{ include "fleet-management.fullname" . }}-config
              key: ENVIRONMENT
        - name: DEBUG
          valueFrom:
            configMapKeyRef:
              name: {{ include "fleet-management.fullname" . }}-config
              key: DEBUG
        {{- with .Values.config.failRate }}
        - name: FAIL_RATE
          value: {{ . | quote }}
        {{- end }}
        - name: TELEMETRY_SERVICE_URL
          value: "http://{{ include "fleet-management.fullname" . }}-telemetry:8001"
        - name: REDIS_URL
          value: "redis://{{ include "fleet-management.fullname" . }}-redis:6379/0"
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: {{ include "fleet-management.fullname" . }}-secrets
              key: FLEET_DATABASE_URL
        - name: SECRET_KEY
          valueFrom:
            secretKeyRef:
              name: {{ include "fleet-management.fullname" . }}-secrets
              key: SECRET_KEY
        - name: SERVICE_API_KEY
          valueFrom:
            secretKeyRef:
              name: {{ include "fleet-management.fullname" . }}-secrets
              key: SERVICE_API_KEY
      resources:
        {{- toYaml .Values.resources.fleet | nindent 8 }}
      readinessProbe:
        httpGet:
          path: /
          port: 8000
        initialDelaySeconds: 20
        periodSeconds: 5
      livenessProbe:
        httpGet:
          path: /
          port: 8000
        initialDelaySeconds: 40
        periodSeconds: 10
{{- end }}
