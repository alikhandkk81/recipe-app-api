FROM python:3.9-alpine3.13
LABEL maintainer="alikhandkk81.com"

ENV PYTHONUNBUFFERED=1

# Install build dependencies
RUN apk add --no-cache \
    build-base \
    libffi-dev \
    musl-dev \
    gcc \
    postgresql-dev \
    jpeg-dev \
    zlib-dev

# Copy requirements first
COPY ./requirements.txt /tmp/requirements.txt
COPY ./requirements.dev.txt /tmp/requirements.dev.txt

ARG DEV=false

# Create virtual environment and install deps
RUN python -m venv /py \
    && /py/bin/pip install --upgrade pip \
    && /py/bin/pip install -r /tmp/requirements.txt \
    && if [ "$DEV" = "true" ]; then \
         /py/bin/pip install -r /tmp/requirements.dev.txt ; \
       fi \
    && rm -rf /tmp

# Copy app code
COPY ./app /app
WORKDIR /app

# Add non-root user (Alpine style)
RUN adduser -D -H django-user
USER django-user

ENV PATH="/py/bin:$PATH"
EXPOSE 8000

CMD ["python", "manage.py", "runserver", "0.0.0.0:8000"]
