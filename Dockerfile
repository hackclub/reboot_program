FROM dhi.io/ruby:4-dev AS build

WORKDIR /rails

ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_VERSION="system" \
    BUNDLE_WITHOUT="development:test"

COPY Gemfile Gemfile.lock ./
RUN bundle install && \
    rm -rf ~/.bundle/ "${GEM_HOME}"/cache "${GEM_HOME}"/bundler/gems/*/.git && \
    bundle exec bootsnap precompile --gemfile

COPY . .

RUN bundle exec bootsnap precompile app/ lib/ && \
    mkdir -p /usr/local/lib && cp /usr/lib/*-linux-gnu/libjemalloc.so.2 /usr/local/lib/

FROM dhi.io/ruby:4 AS runtime

WORKDIR /rails

ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_VERSION="system" \
    BUNDLE_WITHOUT="development:test" \
    LD_PRELOAD="/usr/local/lib/libjemalloc.so.2"

COPY --from=build /usr/local/lib/libjemalloc.so.2 /usr/local/lib/libjemalloc.so.2
COPY --from=build /usr/local/bundle /usr/local/bundle
COPY --from=build --chown=65532:65532 /rails /rails

USER 65532

ENTRYPOINT ["ruby", "bin/docker-entrypoint"]

EXPOSE 3000
CMD ["ruby", "bin/rails", "server", "-b", "0.0.0.0", "-p", "3000"]
