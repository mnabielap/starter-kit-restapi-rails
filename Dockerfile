# Use the official Ruby 3.4 image (Slim version for a smaller image size)
FROM ruby:3.4-slim

# Install essential Linux packages required for Rails and PostgreSQL
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y build-essential libpq-dev git pkg-config libyaml-dev && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Set the working directory inside the container
WORKDIR /usr/src/app

# Install application gems
COPY Gemfile Gemfile.lock ./
RUN bundle install

# Copy the rest of the application code
COPY . .

# Create a directory for persistent media storage
RUN mkdir -p /usr/src/app/storage

# Copy and set execution permissions for the entrypoint script
COPY entrypoint.sh /usr/bin/
RUN chmod +x /usr/bin/entrypoint.sh
ENTRYPOINT ["entrypoint.sh"]

# Expose the port your app runs on
EXPOSE 5005

# Start the Puma server
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0", "-p", "5005"]