# Prerequisites

## Local Mac tools

- Bash or zsh
- AWS CLI v2
- `jq`
- Python 3.10+
- Microsoft `sqlcmd`
- Snowflake CLI (`snow`) or SnowSQL (`snowsql`)
- A browser for Snowflake external-browser authentication

Common Homebrew installations:

```bash
brew install awscli jq python
brew tap microsoft/mssql-release https://github.com/Microsoft/homebrew-mssql-release
brew update
ACCEPT_EULA=Y brew install mssql-tools18
```

Install Snowflake CLI using the current Snowflake instructions, then configure a connection named `novelty` or change `SNOWFLAKE_CONNECTION` in `.env`.

## AWS permissions

The deployment identity needs sufficient rights for this pilot, including:

- S3 bucket creation and configuration
- IAM role and inline policy management
- Glue database/table management
- Lake Formation administration and grants
- STS caller identity

Use a dedicated sandbox AWS account when possible.

## Snowflake permissions

The Snowflake connection should initially use `ACCOUNTADMIN` because the setup creates:

- Catalog and storage integrations
- A catalog-linked database
- A warehouse
- Roles and grants

After deployment, normal dbt execution can use the `NOVELTY_MARGIN_ENGINEER` role once its ownership and privileges are adjusted for your account.

## Source connectivity

The Mac must be able to connect to SQL Server over TCP 1433 or the configured port. Confirm the EC2 security group allows your current public IP.
