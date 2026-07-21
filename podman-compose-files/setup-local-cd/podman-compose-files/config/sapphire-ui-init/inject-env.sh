#!/bin/sh
# Runtime environment variable injection for Vite apps

set -e

echo "🔧 Injecting runtime environment variables..."

# Create the runtime config file
cat > /app/dist/env-config.js << EOF
window.__ENV__ = {
  VITE_KEYCLOAK_URL: '${VITE_KEYCLOAK_URL}',
  VITE_KEYCLOAK_REALM: '${VITE_KEYCLOAK_REALM}',
  VITE_KEYCLOAK_CLIENT_ID: '${VITE_KEYCLOAK_CLIENT_ID}',
  VITE_KEYCLOAK_REDIRECT_URI: '${VITE_KEYCLOAK_REDIRECT_URI}',
  VITE_KEYCLOAK_POST_LOGOUT_REDIRECT_URI: '${VITE_KEYCLOAK_POST_LOGOUT_REDIRECT_URI}',
  VITE_BFF_API_URL: '${VITE_BFF_API_URL}',
  VITE_NOTIFICATION_API_URL: '${VITE_NOTIFICATION_API_URL}',
  VITE_BFF_BASE_URL: '${VITE_BFF_BASE_URL}',
  VITE_WELLNESS_COACH_API_URL: '${VITE_WELLNESS_COACH_API_URL}'
};
EOF

echo "✅ Created /app/dist/env-config.js"

# Inject the script tag into index.html
INDEX_HTML="/app/dist/index.html"
if [ -f "$INDEX_HTML" ]; then
    # Check if script tag already exists
    if ! grep -q "env-config.js" "$INDEX_HTML"; then
        # Insert script tag before closing </head> tag
        sed -i 's|</head>|  <script src="/env-config.js"></script>\n  </head>|' "$INDEX_HTML"
        echo "✅ Injected env-config.js into index.html"
    else
        echo "ℹ️  env-config.js already injected in index.html"
    fi
else
    echo "❌ Could not find index.html at $INDEX_HTML"
    exit 1
fi

echo "📋 Environment variables:"
echo "  VITE_KEYCLOAK_URL: ${VITE_KEYCLOAK_URL}"
echo "  VITE_KEYCLOAK_REALM: ${VITE_KEYCLOAK_REALM}"
echo "  VITE_KEYCLOAK_CLIENT_ID: ${VITE_KEYCLOAK_CLIENT_ID}"
echo "  VITE_BFF_API_URL: ${VITE_BFF_API_URL}"
echo "  VITE_NOTIFICATION_API_URL: ${VITE_NOTIFICATION_API_URL}"
echo "  VITE_BFF_BASE_URL: ${VITE_BFF_BASE_URL}"
echo "  VITE_WELLNESS_COACH_API_URL: ${VITE_WELLNESS_COACH_API_URL}"
# Start the application
echo "🚀 Starting Vite preview server..."
exec npm run preview -- --host 0.0.0.0 --port 5173

# Made with Bob
