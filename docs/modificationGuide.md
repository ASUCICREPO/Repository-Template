# Project Modification Guide

This guide is for developers who want to extend, customize, or modify [INSERT_PROJECT_NAME].

---

## Introduction

This document provides guidance on how to modify and extend [INSERT_PROJECT_NAME]. Whether you want to add new features, change existing behavior, or customize the application for your needs, this guide will help you understand the codebase and make changes effectively.

---

## Table of Contents

- [Project Structure Overview](#project-structure-overview)
- [Frontend Modifications](#frontend-modifications)
- [Backend Modifications](#backend-modifications)
- [Adding New Features](#adding-new-features)
- [Changing AI/ML Models](#changing-aiml-models)
- [Database Modifications](#database-modifications)
- [Best Practices](#best-practices)

---

## Project Structure Overview

```
├── backend/
│   ├── bin/backend.ts         # CDK app entry point
│   ├── lib/backend-stack.ts   # Infrastructure definitions
│   └── lambda/                # Lambda function handlers (Python, one directory per function)
├── frontend/
│   ├── app/                   # Next.js pages and components
│   └── public/                # Static assets
└── docs/                      # Documentation
```

---

## Frontend Modifications

### Changing the UI Theme

**Location**: `frontend/app/globals.css`

[INSERT_THEME_MODIFICATION_INSTRUCTIONS]

### Adding New Pages

**Location**: `frontend/app/`

1. Create a new directory for your page
2. Add a `page.tsx` file
3. [INSERT_ADDITIONAL_STEPS]

### Modifying Components

**Location**: `frontend/app/components/` (if exists)

[INSERT_COMPONENT_MODIFICATION_INSTRUCTIONS]

---

## Backend Modifications

### Adding New Lambda Functions

**Location**: `backend/lambda/<function-name>/` (kebab-case directory, one per function)

1. Create a new directory under `backend/lambda/` for the function
2. Implement the handler (Python, snake_case files, entry point `lambda_handler(event, context)`)
3. Define the Lambda in the CDK stack in `backend/lib/backend-stack.ts`, with its own narrowly-scoped IAM role

Give each function a single responsibility and the least privilege it needs — see `standards/backend.md`.

**Example**:
```python
# backend/lambda/example-function/handler.py
import json
import logging

logger = logging.getLogger()
logger.setLevel(logging.INFO)


def lambda_handler(event, context):
    # Your logic here
    return {
        "statusCode": 200,
        "body": json.dumps({"message": "Success"}),
    }
```

### Modifying the CDK Stack

**Location**: `backend/lib/backend-stack.ts`

[INSERT_CDK_MODIFICATION_INSTRUCTIONS]

### Adding New API Endpoints

1. Define the Lambda function
2. Add API Gateway integration in the stack
3. Update API documentation

---

## Adding New Features

### Feature: [INSERT_FEATURE_NAME]

**Files to modify**:
- [INSERT_FILE_1]
- [INSERT_FILE_2]

**Steps**:
1. [INSERT_STEP_1]
2. [INSERT_STEP_2]
3. [INSERT_STEP_3]

---

## Changing AI/ML Models

### Switching Bedrock Models

**Location**: [INSERT_MODEL_CONFIG_LOCATION]

[INSERT_MODEL_CHANGE_INSTRUCTIONS]

### Modifying Prompts

**Location**: [INSERT_PROMPT_LOCATION]

[INSERT_PROMPT_MODIFICATION_INSTRUCTIONS]

---

## Database Modifications

### Adding New Tables

[INSERT_DATABASE_MODIFICATION_INSTRUCTIONS]

### Modifying Schema

[INSERT_SCHEMA_MODIFICATION_INSTRUCTIONS]

---

## Best Practices

1. **Test locally before deploying** - Use `cdk synth` to validate changes
2. **Use environment variables** - Don't hardcode sensitive values
3. **Follow existing patterns** - Maintain consistency with the codebase
4. **Update documentation** - Keep docs in sync with code changes
5. **Version control** - Make small, focused commits

---

## Testing Your Changes

### Local Testing

```bash
# Frontend
cd frontend
npm run dev

# Backend (synthesize CDK)
cd backend
cdk synth
```

### Deployment Testing

```bash
cd backend
cdk deploy --hotswap  # For faster Lambda updates
```

---

## Conclusion

This project is designed to be extensible. We encourage developers to modify and improve the system to better serve their needs. If you create useful extensions, consider contributing back to the project.

For questions or support, please [INSERT_SUPPORT_INSTRUCTIONS].

