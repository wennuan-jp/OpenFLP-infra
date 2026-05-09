# 1. The User Pool
resource "aws_cognito_user_pool" "main" {
  name = "openflp-user-pool"

  # Use email as the primary username
  username_attributes = ["email"]

  # Schema to ensure email is required and valid
  schema {
    attribute_data_type = "String"
    name                = "email"
    required            = true
    mutable             = true

    string_attribute_constraints {
      min_length = 5
      max_length = 100
    }
  }

  password_policy {
    minimum_length    = 6
    require_lowercase = false
    require_numbers   = true
    require_symbols   = false
    require_uppercase = false
  }

  auto_verified_attributes = ["email"]
}

# 2. The Cognito Domain (Needed for the "View Login Page" / Hosted UI)
resource "aws_cognito_user_pool_domain" "main" {
  domain       = "openflp-auth-${random_id.suffix.hex}" # Ensuring global uniqueness
  user_pool_id = aws_cognito_user_pool.main.id
}

resource "random_id" "suffix" {
  byte_length = 4
}

# 3. The App Client (SPA specific)
resource "aws_cognito_user_pool_client" "spa_client" {
  name         = "openflp-web-client"
  user_pool_id = aws_cognito_user_pool.main.id

  # CRITICAL FOR SPAs: No client secret
  generate_secret = false

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["email", "openid", "phone", ]

  # Using your specific ngrok URL
  callback_urls = ["https://audry-snippy-humanely.ngrok-free.dev/auth-token"]
  logout_urls   = ["https://audry-snippy-humanely.ngrok-free.dev/"]

  supported_identity_providers = ["COGNITO"]
}

# 4. Essential Outputs for your .env file
output "cognito_region" {
  value = "ap-northeast-3" # Update if you change provider region
}

output "cognito_user_pool_id" {
  value = aws_cognito_user_pool.main.id
}

output "cognito_client_id" {
  value = aws_cognito_user_pool_client.spa_client.id
}

output "cognito_domain" {
  value = "${aws_cognito_user_pool_domain.main.domain}.auth.ap-northeast-3.amazoncognito.com"
}
