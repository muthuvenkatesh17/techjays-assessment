FROM public.ecr.aws/lambda/python:3.9

# Copy function code
COPY user_service.py ${LAMBDA_TASK_ROOT}

# Install dependencies
COPY requirements.txt .
RUN pip install -r requirements.txt

# Set the CMD to your handler
CMD [ "user_service.handler" ]
