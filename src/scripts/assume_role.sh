PARAM_ROLE_ARN=$(eval echo "\$$PARAM_ROLE_ARN")

# SEE: https://circleci.com/docs/guides/permissions-authentication/openid-connect-tokens/
if [ "${PARAM_OIDC_TOKEN_VERSION}" = "v3" ]; then
  OIDC_TOKEN="${CIRCLE_OIDC_TOKEN_V3:-}"
  if [ -z "${OIDC_TOKEN}" ]; then
    echo "CIRCLE_OIDC_TOKEN_V3 is empty. V3 tokens are not issued for pipelines without a checkout source."
    exit 1
  fi
else
  OIDC_TOKEN="${CIRCLE_OIDC_TOKEN_V2}"
fi

# SEE: https://awscli.amazonaws.com/v2/documentation/api/latest/reference/sts/assume-role-with-web-identity.html
credentials=$(aws sts assume-role-with-web-identity \
  --role-arn "${PARAM_ROLE_ARN}" \
  --web-identity-token "${OIDC_TOKEN}" \
  --role-session-name "CircleCI" \
  --duration-seconds "${PARAM_DURATION_SECOND}" \
  --query "Credentials" \
  --output "json")

{
  echo "export AWS_ACCESS_KEY_ID=\"$(echo "$credentials" | jq -r '.AccessKeyId')\""
  echo "export AWS_SECRET_ACCESS_KEY=\"$(echo "$credentials" | jq -r '.SecretAccessKey')\""
  echo "export AWS_SESSION_TOKEN=\"$(echo "$credentials" | jq -r '.SessionToken')\""
} >> "${BASH_ENV}"
