FROM ruby:2.7-slim

WORKDIR /app

# Redirect Bullseye repositories to archive.debian.org
RUN echo "deb http://archive.debian.org/debian bullseye main contrib non-free" > /etc/apt/sources.list && \
  echo "deb http://archive.debian.org/debian bullseye-updates main contrib non-free" >> /etc/apt/sources.list && \
  echo "deb http://archive.debian.org/debian-security bullseye-security main contrib non-free" >> /etc/apt/sources.list && \
  echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until


RUN apt-get update && \
    apt-get install --no-install-recommends -y \
    build-essential \
    libpq-dev \
    && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

ARG RAILS_ENV=production
ENV RAILS_ENV=$RAILS_ENV

ADD ./Gemfile /app/
ADD ./Gemfile.lock /app/

RUN bundle config --global jobs `cat /proc/cpuinfo | grep processor | wc -l | xargs -I % expr % - 1` && \
  if echo "development test" | grep -w "$RAILS_ENV"; then \
  bundle install; \
  else bundle install --without development test; fi

ADD ./ /app

EXPOSE 80

CMD ["/app/scripts/docker/start.sh"]
