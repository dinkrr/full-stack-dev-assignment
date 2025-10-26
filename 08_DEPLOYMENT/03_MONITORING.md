# Monitoring and Observability Guide - Campus Voice

## 📊 Overview

Comprehensive monitoring and observability setup for Campus Voice application, including metrics collection, logging, alerting, and performance monitoring across all infrastructure components.

## 🔍 Monitoring Stack Architecture

```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   Application   │────│    Prometheus    │────│    Grafana      │
│    Metrics      │    │   (Metrics DB)   │    │  (Visualization)│
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                │
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   System Logs   │────│   Elasticsearch  │────│     Kibana      │
│   (ELK Stack)   │    │   (Log Storage)   │    │  (Log Analysis) │
└─────────────────┘    └──────────────────┘    └─────────────────┘
                                │
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   APM Traces    │────│      Jaeger      │────│   AlertManager  │
│  (Distributed)  │    │  (Trace Storage) │    │   (Alerting)    │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## 📈 Prometheus Configuration

### Prometheus Server Setup

Create `monitoring/prometheus/prometheus.yml`:

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s
  external_labels:
    cluster: 'campus-voice-production'
    environment: 'production'

rule_files:
  - "alert_rules.yml"
  - "recording_rules.yml"

alerting:
  alertmanagers:
    - static_configs:
        - targets:
          - alertmanager:9093

scrape_configs:
  # Prometheus itself
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']
    scrape_interval: 30s

  # Campus Voice Backend API
  - job_name: 'campus-voice-api'
    static_configs:
      - targets: ['backend:5000']
    metrics_path: '/api/metrics'
    scrape_interval: 15s
    scrape_timeout: 10s
    honor_labels: true
    params:
      format: ['prometheus']

  # Campus Voice Frontend
  - job_name: 'campus-voice-frontend'
    static_configs:
      - targets: ['frontend:80']
    metrics_path: '/metrics'
    scrape_interval: 30s

  # MongoDB Exporter
  - job_name: 'mongodb'
    static_configs:
      - targets: ['mongodb-exporter:9216']
    scrape_interval: 30s

  # Redis Exporter
  - job_name: 'redis'
    static_configs:
      - targets: ['redis-exporter:9121']
    scrape_interval: 30s

  # Node Exporter (System Metrics)
  - job_name: 'node-exporter'
    static_configs:
      - targets: ['node-exporter:9100']
    scrape_interval: 30s

  # Nginx Exporter
  - job_name: 'nginx'
    static_configs:
      - targets: ['nginx-exporter:9113']
    scrape_interval: 30s

  # cAdvisor (Container Metrics)
  - job_name: 'cadvisor'
    static_configs:
      - targets: ['cadvisor:8080']
    scrape_interval: 30s

  # Blackbox Exporter (Endpoint Monitoring)
  - job_name: 'blackbox'
    metrics_path: /probe
    params:
      module: [http_2xx]
    static_configs:
      - targets:
        - https://campusvoice.example.com
        - https://api.campusvoice.example.com/api/health
    relabel_configs:
      - source_labels: [__address__]
        target_label: __param_target
      - source_labels: [__param_target]
        target_label: instance
      - target_label: __address__
        replacement: blackbox-exporter:9115

  # Custom Application Metrics
  - job_name: 'campus-voice-custom'
    static_configs:
      - targets: ['backend:5000']
    metrics_path: '/api/custom-metrics'
    scrape_interval: 60s
```

### Alert Rules

Create `monitoring/prometheus/alert_rules.yml`:

```yaml
groups:
  - name: campus_voice_alerts
    rules:
      # High Error Rate
      - alert: HighErrorRate
        expr: rate(http_requests_total{status_code=~"5.."}[5m]) > 0.1
        for: 5m
        labels:
          severity: critical
          service: campus-voice
        annotations:
          summary: "High error rate detected"
          description: "Error rate is {{ $value }} errors per second"

      # High Response Time
      - alert: HighResponseTime
        expr: histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m])) > 2
        for: 10m
        labels:
          severity: warning
          service: campus-voice
        annotations:
          summary: "High response time detected"
          description: "95th percentile response time is {{ $value }} seconds"

      # High Memory Usage
      - alert: HighMemoryUsage
        expr: (node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes) / node_memory_MemTotal_bytes > 0.85
        for: 10m
        labels:
          severity: warning
          service: campus-voice
        annotations:
          summary: "High memory usage detected"
          description: "Memory usage is {{ $value | humanizePercentage }}"

      # High CPU Usage
      - alert: HighCPUUsage
        expr: 100 - (avg by(instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100) > 80
        for: 15m
        labels:
          severity: warning
          service: campus-voice
        annotations:
          summary: "High CPU usage detected"
          description: "CPU usage is {{ $value }}%"

      # Database Connection Issues
      - alert: DatabaseConnectionDown
        expr: mongodb_up == 0
        for: 5m
        labels:
          severity: critical
          service: campus-voice
        annotations:
          summary: "Database connection is down"
          description: "MongoDB connection is not available"

      # Application Down
      - alert: ApplicationDown
        expr: up{job="campus-voice-api"} == 0
        for: 2m
        labels:
          severity: critical
          service: campus-voice
        annotations:
          summary: "Campus Voice API is down"
          description: "Campus Voice API has been down for more than 2 minutes"

      # Disk Space Usage
      - alert: HighDiskUsage
        expr: (node_filesystem_size_bytes{fstype!="tmpfs"} - node_filesystem_free_bytes{fstype!="tmpfs"}) / node_filesystem_size_bytes{fstype!="tmpfs"} > 0.85
        for: 10m
        labels:
          severity: warning
          service: campus-voice
        annotations:
          summary: "High disk usage detected"
          description: "Disk usage is {{ $value | humanizePercentage }} on {{ $labels.device }}"

      # SSL Certificate Expiry
      - alert: SSLCertificateExpiry
        expr: probe_ssl_earliest_cert_expiry - time() < 7 * 24 * 3600
        for: 1h
        labels:
          severity: warning
          service: campus-voice
        annotations:
          summary: "SSL certificate expiring soon"
          description: "SSL certificate for {{ $labels.instance }} expires in {{ $value | humanizeDuration }}"

  - name: campus_voice_business_metrics
    rules:
      # High User Registration Rate
      - alert: UnusualRegistrationSpike
        expr: increase(user_registrations_total[1h]) > 100
        for: 5m
        labels:
          severity: info
          service: campus-voice
        annotations:
          summary: "Unusual spike in user registrations"
          description: "{{ $value }} new registrations in the last hour"

      # Low Active Users
      - alert: LowActiveUsers
        expr: active_users_current < 10
        for: 30m
        labels:
          severity: info
          service: campus-voice
        annotations:
          summary: "Low number of active users"
          description: "Only {{ $value }} active users currently"

      # High Review Submission Rate
      - alert: HighReviewSubmissionRate
        expr: rate(reviews_submitted_total[5m]) > 2
        for: 10m
        labels:
          severity: info
          service: campus-voice
        annotations:
          summary: "High review submission rate"
          description: "{{ $value }} reviews submitted per second"
```

### Recording Rules

Create `monitoring/prometheus/recording_rules.yml`:

```yaml
groups:
  - name: campus_voice_recording_rules
    interval: 30s
    rules:
      # Request rate per minute
      - record: campus_voice:request_rate_5m
        expr: rate(http_requests_total[5m])

      # Error rate percentage
      - record: campus_voice:error_rate_5m
        expr: rate(http_requests_total{status_code=~"5.."}[5m]) / rate(http_requests_total[5m])

      # Average response time
      - record: campus_voice:response_time_avg_5m
        expr: rate(http_request_duration_seconds_sum[5m]) / rate(http_request_duration_seconds_count[5m])

      # Database query rate
      - record: campus_voice:db_query_rate_5m
        expr: rate(database_queries_total[5m])

      # Active user count
      - record: campus_voice:active_users
        expr: count(increase(user_activity_total[5m]))

      # Resource utilization
      - record: campus_voice:cpu_utilization
        expr: 100 - (avg(rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)

      - record: campus_voice:memory_utilization
        expr: (1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100
```

## 📊 Grafana Dashboards

### Main Application Dashboard

Create `monitoring/grafana/dashboards/campus-voice-overview.json`:

```json
{
  "dashboard": {
    "id": null,
    "title": "Campus Voice - Application Overview",
    "tags": ["campus-voice", "overview"],
    "timezone": "browser",
    "panels": [
      {
        "id": 1,
        "title": "Request Rate",
        "type": "stat",
        "targets": [
          {
            "expr": "sum(rate(http_requests_total[5m]))",
            "refId": "A"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "unit": "reqps",
            "thresholds": {
              "steps": [
                {"color": "green", "value": null},
                {"color": "yellow", "value": 100},
                {"color": "red", "value": 500}
              ]
            }
          }
        },
        "gridPos": {"h": 8, "w": 6, "x": 0, "y": 0}
      },
      {
        "id": 2,
        "title": "Error Rate",
        "type": "stat",
        "targets": [
          {
            "expr": "sum(rate(http_requests_total{status_code=~\"5..\"}[5m])) / sum(rate(http_requests_total[5m])) * 100",
            "refId": "A"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "unit": "percent",
            "thresholds": {
              "steps": [
                {"color": "green", "value": null},
                {"color": "yellow", "value": 1},
                {"color": "red", "value": 5}
              ]
            }
          }
        },
        "gridPos": {"h": 8, "w": 6, "x": 6, "y": 0}
      },
      {
        "id": 3,
        "title": "Average Response Time",
        "type": "stat",
        "targets": [
          {
            "expr": "histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))",
            "refId": "A"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "unit": "s",
            "thresholds": {
              "steps": [
                {"color": "green", "value": null},
                {"color": "yellow", "value": 1},
                {"color": "red", "value": 3}
              ]
            }
          }
        },
        "gridPos": {"h": 8, "w": 6, "x": 12, "y": 0}
      },
      {
        "id": 4,
        "title": "Active Users",
        "type": "stat",
        "targets": [
          {
            "expr": "active_users_current",
            "refId": "A"
          }
        ],
        "fieldConfig": {
          "defaults": {
            "unit": "short",
            "thresholds": {
              "steps": [
                {"color": "red", "value": null},
                {"color": "yellow", "value": 10},
                {"color": "green", "value": 50}
              ]
            }
          }
        },
        "gridPos": {"h": 8, "w": 6, "x": 18, "y": 0}
      },
      {
        "id": 5,
        "title": "Request Rate Over Time",
        "type": "graph",
        "targets": [
          {
            "expr": "sum(rate(http_requests_total[5m])) by (method)",
            "refId": "A",
            "legendFormat": "{{method}}"
          }
        ],
        "yAxes": [
          {
            "label": "Requests/sec",
            "show": true
          }
        ],
        "gridPos": {"h": 8, "w": 12, "x": 0, "y": 8}
      },
      {
        "id": 6,
        "title": "Response Time Percentiles",
        "type": "graph",
        "targets": [
          {
            "expr": "histogram_quantile(0.50, rate(http_request_duration_seconds_bucket[5m]))",
            "refId": "A",
            "legendFormat": "50th percentile"
          },
          {
            "expr": "histogram_quantile(0.95, rate(http_request_duration_seconds_bucket[5m]))",
            "refId": "B",
            "legendFormat": "95th percentile"
          },
          {
            "expr": "histogram_quantile(0.99, rate(http_request_duration_seconds_bucket[5m]))",
            "refId": "C",
            "legendFormat": "99th percentile"
          }
        ],
        "yAxes": [
          {
            "label": "Response Time (s)",
            "show": true
          }
        ],
        "gridPos": {"h": 8, "w": 12, "x": 12, "y": 8}
      }
    ],
    "time": {
      "from": "now-1h",
      "to": "now"
    },
    "refresh": "30s"
  }
}
```

### Infrastructure Dashboard

Create `monitoring/grafana/dashboards/infrastructure.json`:

```json
{
  "dashboard": {
    "id": null,
    "title": "Campus Voice - Infrastructure",
    "tags": ["campus-voice", "infrastructure"],
    "panels": [
      {
        "id": 1,
        "title": "CPU Usage",
        "type": "graph",
        "targets": [
          {
            "expr": "100 - (avg(rate(node_cpu_seconds_total{mode=\"idle\"}[5m])) * 100)",
            "refId": "A",
            "legendFormat": "CPU Usage %"
          }
        ],
        "gridPos": {"h": 8, "w": 12, "x": 0, "y": 0}
      },
      {
        "id": 2,
        "title": "Memory Usage",
        "type": "graph",
        "targets": [
          {
            "expr": "(1 - (node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)) * 100",
            "refId": "A",
            "legendFormat": "Memory Usage %"
          }
        ],
        "gridPos": {"h": 8, "w": 12, "x": 12, "y": 0}
      },
      {
        "id": 3,
        "title": "Disk I/O",
        "type": "graph",
        "targets": [
          {
            "expr": "rate(node_disk_reads_completed_total[5m])",
            "refId": "A",
            "legendFormat": "Reads/sec"
          },
          {
            "expr": "rate(node_disk_writes_completed_total[5m])",
            "refId": "B",
            "legendFormat": "Writes/sec"
          }
        ],
        "gridPos": {"h": 8, "w": 12, "x": 0, "y": 8}
      },
      {
        "id": 4,
        "title": "Network Traffic",
        "type": "graph",
        "targets": [
          {
            "expr": "rate(node_network_receive_bytes_total[5m])",
            "refId": "A",
            "legendFormat": "Received bytes/sec"
          },
          {
            "expr": "rate(node_network_transmit_bytes_total[5m])",
            "refId": "B",
            "legendFormat": "Transmitted bytes/sec"
          }
        ],
        "gridPos": {"h": 8, "w": 12, "x": 12, "y": 8}
      }
    ]
  }
}
```

## 🚨 AlertManager Configuration

Create `monitoring/alertmanager/alertmanager.yml`:

```yaml
global:
  smtp_smarthost: 'smtp.gmail.com:587'
  smtp_from: 'alerts@campusvoice.example.com'
  smtp_auth_username: 'alerts@campusvoice.example.com'
  smtp_auth_password: 'your-app-password'

route:
  group_by: ['alertname', 'cluster', 'service']
  group_wait: 10s
  group_interval: 10s
  repeat_interval: 1h
  receiver: 'default'
  routes:
    - match:
        severity: critical
      receiver: 'critical-alerts'
      group_wait: 5s
      repeat_interval: 30m
    
    - match:
        severity: warning
      receiver: 'warning-alerts'
      repeat_interval: 2h
    
    - match:
        severity: info
      receiver: 'info-alerts'
      repeat_interval: 4h

receivers:
  - name: 'default'
    email_configs:
      - to: 'devops@campusvoice.example.com'
        subject: 'Campus Voice Alert: {{ .GroupLabels.alertname }}'
        body: |
          {{ range .Alerts }}
          Alert: {{ .Annotations.summary }}
          Description: {{ .Annotations.description }}
          Instance: {{ .Labels.instance }}
          Severity: {{ .Labels.severity }}
          {{ end }}

  - name: 'critical-alerts'
    email_configs:
      - to: 'oncall@campusvoice.example.com,devops@campusvoice.example.com'
        subject: '🚨 CRITICAL: Campus Voice Alert'
        body: |
          CRITICAL ALERT TRIGGERED
          
          {{ range .Alerts }}
          Alert: {{ .Annotations.summary }}
          Description: {{ .Annotations.description }}
          Instance: {{ .Labels.instance }}
          Time: {{ .StartsAt }}
          {{ end }}
    
    slack_configs:
      - api_url: 'YOUR_SLACK_WEBHOOK_URL'
        channel: '#alerts'
        title: '🚨 Critical Alert - Campus Voice'
        text: '{{ range .Alerts }}{{ .Annotations.summary }}: {{ .Annotations.description }}{{ end }}'
    
    pagerduty_configs:
      - routing_key: 'YOUR_PAGERDUTY_INTEGRATION_KEY'
        description: '{{ range .Alerts }}{{ .Annotations.summary }}{{ end }}'

  - name: 'warning-alerts'
    email_configs:
      - to: 'devops@campusvoice.example.com'
        subject: '⚠️ WARNING: Campus Voice Alert'
        body: |
          WARNING ALERT
          
          {{ range .Alerts }}
          Alert: {{ .Annotations.summary }}
          Description: {{ .Annotations.description }}
          Instance: {{ .Labels.instance }}
          {{ end }}
    
    slack_configs:
      - api_url: 'YOUR_SLACK_WEBHOOK_URL'
        channel: '#monitoring'
        title: '⚠️ Warning - Campus Voice'
        text: '{{ range .Alerts }}{{ .Annotations.summary }}{{ end }}'

  - name: 'info-alerts'
    slack_configs:
      - api_url: 'YOUR_SLACK_WEBHOOK_URL'
        channel: '#general'
        title: 'ℹ️ Info - Campus Voice'
        text: '{{ range .Alerts }}{{ .Annotations.summary }}{{ end }}'

inhibit_rules:
  - source_match:
      severity: 'critical'
    target_match:
      severity: 'warning'
    equal: ['alertname', 'cluster', 'service']
```

## 📋 Logging with ELK Stack

### Elasticsearch Configuration

Create `monitoring/elasticsearch/elasticsearch.yml`:

```yaml
cluster.name: campus-voice-logs
node.name: ${HOSTNAME}
path.data: /usr/share/elasticsearch/data
path.logs: /usr/share/elasticsearch/logs

network.host: 0.0.0.0
http.port: 9200

discovery.type: single-node

xpack.security.enabled: false
xpack.monitoring.collection.enabled: true

# Memory settings
bootstrap.memory_lock: true

# Index settings
action.auto_create_index: .monitoring*,.watches,.triggered_watches,.watcher-history*,.ml*

# Cluster settings
cluster.routing.allocation.disk.threshold_enabled: true
cluster.routing.allocation.disk.watermark.low: 85%
cluster.routing.allocation.disk.watermark.high: 90%
cluster.routing.allocation.disk.watermark.flood_stage: 95%
```

### Logstash Configuration

Create `monitoring/logstash/pipeline/campus-voice.conf`:

```ruby
input {
  beats {
    port => 5044
  }
  
  tcp {
    port => 5000
    codec => json_lines
  }
  
  http {
    port => 8080
    codec => "json"
  }
}

filter {
  if [fields][service] == "campus-voice-backend" {
    grok {
      match => { 
        "message" => "\[%{TIMESTAMP_ISO8601:timestamp}\] \[%{LOGLEVEL:level}\]: %{GREEDYDATA:log_message}" 
      }
    }
    
    date {
      match => [ "timestamp", "yyyy-MM-dd HH:mm:ss" ]
    }
    
    if [log_message] =~ /HTTP Request/ {
      json {
        source => "log_message"
        target => "request"
      }
    }
    
    if [request][status] {
      if [request][status] >= 400 {
        mutate {
          add_tag => [ "error" ]
        }
      }
      
      if [request][status] >= 500 {
        mutate {
          add_tag => [ "server_error" ]
        }
      }
    }
  }
  
  if [fields][service] == "campus-voice-frontend" {
    grok {
      match => { 
        "message" => "%{COMBINEDAPACHELOG}" 
      }
    }
    
    date {
      match => [ "timestamp", "dd/MMM/yyyy:HH:mm:ss Z" ]
    }
  }
  
  # Geoip for IP addresses
  if [clientip] {
    geoip {
      source => "clientip"
      target => "geoip"
    }
  }
  
  # Parse user agents
  if [agent] {
    useragent {
      source => "agent"
      target => "user_agent"
    }
  }
  
  # Add environment information
  mutate {
    add_field => { 
      "environment" => "${ENVIRONMENT:production}"
      "cluster" => "campus-voice"
    }
  }
}

output {
  elasticsearch {
    hosts => ["elasticsearch:9200"]
    index => "campus-voice-logs-%{+YYYY.MM.dd}"
    template_name => "campus-voice"
    template_pattern => "campus-voice-*"
    template => "/usr/share/logstash/templates/campus-voice-template.json"
  }
  
  # Debug output
  if [level] == "debug" {
    stdout { 
      codec => rubydebug 
    }
  }
  
  # Error logs to separate index
  if "error" in [tags] {
    elasticsearch {
      hosts => ["elasticsearch:9200"]
      index => "campus-voice-errors-%{+YYYY.MM.dd}"
    }
  }
}
```

### Kibana Dashboard

Create `monitoring/kibana/dashboard.json`:

```json
{
  "version": "7.15.0",
  "objects": [
    {
      "id": "campus-voice-logs",
      "type": "index-pattern",
      "attributes": {
        "title": "campus-voice-logs-*",
        "timeFieldName": "@timestamp"
      }
    },
    {
      "id": "campus-voice-dashboard",
      "type": "dashboard",
      "attributes": {
        "title": "Campus Voice Logs Dashboard",
        "panelsJSON": "[{\"version\":\"7.15.0\",\"panelIndex\":\"1\",\"gridData\":{\"x\":0,\"y\":0,\"w\":24,\"h\":15},\"panelConfig\":{\"id\":\"log-timeline\",\"type\":\"histogram\",\"title\":\"Log Volume Over Time\"}}]"
      }
    }
  ]
}
```

## 🔍 Application Performance Monitoring (APM)

### Jaeger Tracing Setup

Create `monitoring/jaeger/docker-compose.yml`:

```yaml
version: '3.8'

services:
  jaeger:
    image: jaegertracing/all-in-one:1.35
    container_name: jaeger
    ports:
      - "16686:16686"
      - "14268:14268"
      - "14250:14250"
      - "6831:6831/udp"
      - "6832:6832/udp"
    environment:
      COLLECTOR_ZIPKIN_HOST_PORT: ":9411"
      SPAN_STORAGE_TYPE: elasticsearch
      ES_SERVER_URLS: http://elasticsearch:9200
      ES_TAGS_AS_FIELDS_ALL: true
    networks:
      - monitoring

  jaeger-agent:
    image: jaegertracing/jaeger-agent:1.35
    container_name: jaeger-agent
    command: ["--reporter.grpc.host-port=jaeger:14250"]
    ports:
      - "5775:5775/udp"
      - "6831:6831/udp"
      - "6832:6832/udp"
      - "5778:5778"
    networks:
      - monitoring
    depends_on:
      - jaeger

networks:
  monitoring:
    external: true
```

### Application Instrumentation

Update `backend/src/middleware/tracing.js`:

```javascript
import { initTracer } from 'jaeger-client';
import opentracing from 'opentracing';

// Initialize Jaeger tracer
const config = {
  serviceName: 'campus-voice-backend',
  reporter: {
    agentHost: process.env.JAEGER_AGENT_HOST || 'localhost',
    agentPort: parseInt(process.env.JAEGER_AGENT_PORT) || 6832,
  },
  sampler: {
    type: 'const',
    param: 1,
  },
};

const options = {
  tags: {
    'campus-voice.version': process.env.APP_VERSION || '1.0.0',
    'campus-voice.environment': process.env.NODE_ENV || 'development',
  },
  logger: {
    info: (msg) => console.log(`JAEGER INFO: ${msg}`),
    error: (msg) => console.error(`JAEGER ERROR: ${msg}`),
  },
};

const tracer = initTracer(config, options);
opentracing.initGlobalTracer(tracer);

// Express middleware for tracing
export const tracingMiddleware = (req, res, next) => {
  const parentSpanContext = tracer.extract(
    opentracing.FORMAT_HTTP_HEADERS,
    req.headers
  );

  const span = tracer.startSpan(
    `HTTP ${req.method} ${req.path}`,
    {
      childOf: parentSpanContext,
      tags: {
        [opentracing.Tags.HTTP_METHOD]: req.method,
        [opentracing.Tags.HTTP_URL]: req.url,
        [opentracing.Tags.SPAN_KIND]: opentracing.Tags.SPAN_KIND_RPC_SERVER,
      },
    }
  );

  // Add span to request object
  req.span = span;

  // Set response headers for downstream tracing
  tracer.inject(span, opentracing.FORMAT_HTTP_HEADERS, res.headers || {});

  // Handle response
  res.on('finish', () => {
    span.setTag(opentracing.Tags.HTTP_STATUS_CODE, res.statusCode);
    
    if (res.statusCode >= 400) {
      span.setTag(opentracing.Tags.ERROR, true);
      span.log({
        event: 'error',
        message: `HTTP ${res.statusCode}`,
      });
    }

    span.finish();
  });

  next();
};

// Database operation tracing
export const traceDbOperation = (operation, collection, query = {}) => {
  const span = tracer.startSpan(`DB ${operation} ${collection}`, {
    tags: {
      'db.type': 'mongodb',
      'db.collection': collection,
      'db.operation': operation,
      'db.query': JSON.stringify(query),
    },
  });

  return {
    finish: (error = null, result = null) => {
      if (error) {
        span.setTag(opentracing.Tags.ERROR, true);
        span.log({
          event: 'error',
          'error.object': error,
          message: error.message,
        });
      } else if (result) {
        span.log({
          event: 'db.result',
          count: Array.isArray(result) ? result.length : 1,
        });
      }
      span.finish();
    },
  };
};

export { tracer };
```

## 📊 Custom Business Metrics

Create `backend/src/middleware/businessMetrics.js`:

```javascript
import promClient from 'prom-client';

// Business-specific metrics
const userRegistrations = new promClient.Counter({
  name: 'user_registrations_total',
  help: 'Total number of user registrations',
  labelNames: ['source', 'user_type'],
});

const reviewsSubmitted = new promClient.Counter({
  name: 'reviews_submitted_total',
  help: 'Total number of reviews submitted',
  labelNames: ['category', 'rating'],
});

const complaintsSubmitted = new promClient.Counter({
  name: 'complaints_submitted_total',
  help: 'Total number of complaints submitted',
  labelNames: ['category', 'priority'],
});

const activeUsers = new promClient.Gauge({
  name: 'active_users_current',
  help: 'Current number of active users',
});

const sessionDuration = new promClient.Histogram({
  name: 'user_session_duration_seconds',
  help: 'Duration of user sessions in seconds',
  buckets: [60, 300, 600, 1800, 3600, 7200],
});

const searchQueries = new promClient.Counter({
  name: 'search_queries_total',
  help: 'Total number of search queries',
  labelNames: ['query_type', 'results_count'],
});

const featureUsage = new promClient.Counter({
  name: 'feature_usage_total',
  help: 'Usage count of application features',
  labelNames: ['feature_name', 'user_type'],
});

// Middleware to track business metrics
export const businessMetricsMiddleware = (req, res, next) => {
  // Track API endpoint usage
  if (req.path.startsWith('/api/')) {
    const endpoint = req.path.split('/')[2]; // Get main endpoint
    featureUsage.inc({ 
      feature_name: endpoint, 
      user_type: req.user?.role || 'anonymous' 
    });
  }

  next();
};

// Helper functions to record business events
export const recordUserRegistration = (source = 'web', userType = 'student') => {
  userRegistrations.inc({ source, user_type: userType });
};

export const recordReviewSubmission = (category, rating) => {
  reviewsSubmitted.inc({ category, rating: rating.toString() });
};

export const recordComplaintSubmission = (category, priority = 'medium') => {
  complaintsSubmitted.inc({ category, priority });
};

export const updateActiveUsers = (count) => {
  activeUsers.set(count);
};

export const recordSessionDuration = (duration) => {
  sessionDuration.observe(duration);
};

export const recordSearchQuery = (queryType, resultsCount) => {
  searchQueries.inc({ 
    query_type: queryType, 
    results_count: resultsCount > 0 ? 'has_results' : 'no_results' 
  });
};

// Register all metrics
const register = new promClient.Registry();
register.registerMetric(userRegistrations);
register.registerMetric(reviewsSubmitted);
register.registerMetric(complaintsSubmitted);
register.registerMetric(activeUsers);
register.registerMetric(sessionDuration);
register.registerMetric(searchQueries);
register.registerMetric(featureUsage);

export { register as businessMetricsRegister };
```

## 🔄 Health Checks

Create `backend/src/routes/health.js`:

```javascript
import express from 'express';
import mongoose from 'mongoose';
import redis from '../config/redis.js';
import { businessMetricsRegister } from '../middleware/businessMetrics.js';

const router = express.Router();

// Basic health check
router.get('/health', async (req, res) => {
  const health = {
    status: 'healthy',
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    environment: process.env.NODE_ENV,
    version: process.env.APP_VERSION || '1.0.0',
    checks: {
      database: 'unknown',
      redis: 'unknown',
      memory: 'unknown',
    },
  };

  try {
    // Database health check
    const dbState = mongoose.connection.readyState;
    health.checks.database = dbState === 1 ? 'healthy' : 'unhealthy';

    // Redis health check
    const redisResponse = await redis.ping();
    health.checks.redis = redisResponse === 'PONG' ? 'healthy' : 'unhealthy';

    // Memory health check
    const memUsage = process.memoryUsage();
    const memUsagePercent = (memUsage.heapUsed / memUsage.heapTotal) * 100;
    health.checks.memory = memUsagePercent < 80 ? 'healthy' : 'warning';
    health.memoryUsage = {
      used: Math.round(memUsage.heapUsed / 1024 / 1024),
      total: Math.round(memUsage.heapTotal / 1024 / 1024),
      percentage: Math.round(memUsagePercent),
    };

    // Overall status
    const allHealthy = Object.values(health.checks).every(
      status => status === 'healthy'
    );
    health.status = allHealthy ? 'healthy' : 'degraded';

    res.status(allHealthy ? 200 : 503).json(health);
  } catch (error) {
    health.status = 'unhealthy';
    health.error = error.message;
    res.status(503).json(health);
  }
});

// Detailed health check
router.get('/health/detailed', async (req, res) => {
  const detailed = {
    timestamp: new Date().toISOString(),
    service: 'campus-voice-backend',
    status: 'healthy',
    details: {
      server: {
        uptime: process.uptime(),
        memory: process.memoryUsage(),
        cpu: process.cpuUsage(),
        version: process.version,
        platform: process.platform,
      },
      database: {
        status: 'unknown',
        responseTime: null,
      },
      redis: {
        status: 'unknown',
        responseTime: null,
      },
      external: {
        emailService: 'unknown',
      },
    },
  };

  try {
    // Database detailed check
    const dbStart = Date.now();
    await mongoose.connection.db.admin().ping();
    detailed.details.database = {
      status: 'healthy',
      responseTime: Date.now() - dbStart,
      connections: mongoose.connection.readyState,
    };

    // Redis detailed check
    const redisStart = Date.now();
    await redis.ping();
    detailed.details.redis = {
      status: 'healthy',
      responseTime: Date.now() - redisStart,
      memory: await redis.memory('usage'),
    };

    res.json(detailed);
  } catch (error) {
    detailed.status = 'unhealthy';
    detailed.error = error.message;
    res.status(503).json(detailed);
  }
});

// Metrics endpoint
router.get('/metrics', async (req, res) => {
  try {
    res.set('Content-Type', businessMetricsRegister.contentType);
    res.end(await businessMetricsRegister.metrics());
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Readiness check
router.get('/ready', async (req, res) => {
  try {
    // Check if all required services are available
    await mongoose.connection.db.admin().ping();
    await redis.ping();
    
    res.status(200).json({ 
      status: 'ready',
      timestamp: new Date().toISOString() 
    });
  } catch (error) {
    res.status(503).json({ 
      status: 'not ready',
      error: error.message,
      timestamp: new Date().toISOString() 
    });
  }
});

// Liveness check
router.get('/live', (req, res) => {
  res.status(200).json({ 
    status: 'alive',
    timestamp: new Date().toISOString(),
    uptime: process.uptime() 
  });
});

export default router;
```

## 🚀 Monitoring Deployment

Create `monitoring/docker-compose.monitoring.yml`:

```yaml
version: '3.8'

services:
  prometheus:
    image: prom/prometheus:latest
    container_name: prometheus
    restart: unless-stopped
    ports:
      - "9090:9090"
    volumes:
      - ./prometheus:/etc/prometheus
      - prometheus_data:/prometheus
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
      - '--storage.tsdb.path=/prometheus'
      - '--web.console.libraries=/etc/prometheus/console_libraries'
      - '--web.console.templates=/etc/prometheus/consoles'
      - '--storage.tsdb.retention.time=200h'
      - '--web.enable-lifecycle'
    networks:
      - monitoring

  grafana:
    image: grafana/grafana:latest
    container_name: grafana
    restart: unless-stopped
    ports:
      - "3000:3000"
    environment:
      GF_SECURITY_ADMIN_PASSWORD: ${GRAFANA_PASSWORD}
      GF_USERS_ALLOW_SIGN_UP: false
      GF_SMTP_ENABLED: true
      GF_SMTP_HOST: smtp.gmail.com:587
      GF_SMTP_USER: alerts@campusvoice.example.com
      GF_SMTP_PASSWORD: ${SMTP_PASSWORD}
      GF_SMTP_FROM_ADDRESS: alerts@campusvoice.example.com
    volumes:
      - grafana_data:/var/lib/grafana
      - ./grafana/provisioning:/etc/grafana/provisioning
      - ./grafana/dashboards:/var/lib/grafana/dashboards
    networks:
      - monitoring
    depends_on:
      - prometheus

  alertmanager:
    image: prom/alertmanager:latest
    container_name: alertmanager
    restart: unless-stopped
    ports:
      - "9093:9093"
    volumes:
      - ./alertmanager:/etc/alertmanager
      - alertmanager_data:/alertmanager
    command:
      - '--config.file=/etc/alertmanager/alertmanager.yml'
      - '--storage.path=/alertmanager'
      - '--web.external-url=http://localhost:9093'
    networks:
      - monitoring

  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:7.15.0
    container_name: elasticsearch
    restart: unless-stopped
    environment:
      discovery.type: single-node
      ES_JAVA_OPTS: "-Xms512m -Xmx512m"
      xpack.security.enabled: false
    ports:
      - "9200:9200"
    volumes:
      - elasticsearch_data:/usr/share/elasticsearch/data
      - ./elasticsearch/elasticsearch.yml:/usr/share/elasticsearch/config/elasticsearch.yml
    networks:
      - monitoring

  logstash:
    image: docker.elastic.co/logstash/logstash:7.15.0
    container_name: logstash
    restart: unless-stopped
    ports:
      - "5000:5000"
      - "5044:5044"
      - "8080:8080"
    volumes:
      - ./logstash/pipeline:/usr/share/logstash/pipeline
      - ./logstash/templates:/usr/share/logstash/templates
    environment:
      LS_JAVA_OPTS: "-Xmx256m -Xms256m"
      ENVIRONMENT: production
    networks:
      - monitoring
    depends_on:
      - elasticsearch

  kibana:
    image: docker.elastic.co/kibana/kibana:7.15.0
    container_name: kibana
    restart: unless-stopped
    ports:
      - "5601:5601"
    environment:
      ELASTICSEARCH_HOSTS: http://elasticsearch:9200
    volumes:
      - ./kibana/kibana.yml:/usr/share/kibana/config/kibana.yml
    networks:
      - monitoring
    depends_on:
      - elasticsearch

  jaeger:
    image: jaegertracing/all-in-one:1.35
    container_name: jaeger
    restart: unless-stopped
    ports:
      - "16686:16686"
      - "14268:14268"
    environment:
      COLLECTOR_ZIPKIN_HOST_PORT: ":9411"
      SPAN_STORAGE_TYPE: elasticsearch
      ES_SERVER_URLS: http://elasticsearch:9200
    networks:
      - monitoring
    depends_on:
      - elasticsearch

  node-exporter:
    image: prom/node-exporter:latest
    container_name: node-exporter
    restart: unless-stopped
    ports:
      - "9100:9100"
    volumes:
      - /proc:/host/proc:ro
      - /sys:/host/sys:ro
      - /:/rootfs:ro
    command:
      - '--path.procfs=/host/proc'
      - '--path.rootfs=/rootfs'
      - '--path.sysfs=/host/sys'
      - '--collector.filesystem.mount-points-exclude=^/(sys|proc|dev|host|etc)($$|/)'
    networks:
      - monitoring

  cadvisor:
    image: gcr.io/cadvisor/cadvisor:latest
    container_name: cadvisor
    restart: unless-stopped
    ports:
      - "8080:8080"
    volumes:
      - /:/rootfs:ro
      - /var/run:/var/run:ro
      - /sys:/sys:ro
      - /var/lib/docker:/var/lib/docker:ro
      - /dev/disk:/dev/disk:ro
    devices:
      - /dev/kmsg
    networks:
      - monitoring

volumes:
  prometheus_data:
  grafana_data:
  alertmanager_data:
  elasticsearch_data:

networks:
  monitoring:
    driver: bridge
```

## 📝 Next Steps

1. **Set up log retention policies** - Configure log rotation and cleanup
2. **Create custom dashboards** - Business-specific monitoring views
3. **Configure alerting channels** - Slack, PagerDuty, email integration
4. **Implement synthetic monitoring** - Uptime checks and user journey tests
5. **Performance testing** - Load testing with monitoring integration

---

**Next**: Proceed to `09_EVALUATION/01_RUBRIC.md` for comprehensive evaluation criteria and assessment rubrics.