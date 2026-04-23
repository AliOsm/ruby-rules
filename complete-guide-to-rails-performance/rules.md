# The Complete Guide to Rails Performance Rules

Source-faithful extraction from *The Complete Guide to Rails Performance* by Nate Berkopec.

## Chapter 3: An Economist, A Physicist, and a Linguist Walk Into a Bar…

### 3.1 Do not optimize until your metrics tell you to

**Rule:** Never optimize anything in your application until measurements identify a real bottleneck; premature or blind optimization is a guaranteed waste of time.  
**Why:** The Pareto principle means 80% of an app's slowness lives in 20% of its code, so spreading effort evenly across unmeasured code is wasted.  
**Reference:** Chapter 3, pp. 9-20  

### 3.2 Focus effort on the top 20% of hot code

**Rule:** Direct performance work at the small minority of code or features where most execution time is spent instead of trying to optimize every line.  
**Why:** Traffic, work, and memory in web applications follow a power-law distribution (often 90/10 or 95/5), so the Pareto 80/20 rule concentrates the wins.  
**Reference:** Chapter 3, pp. 9-20  

### 3.3 Treat measurement as the fundamental performance skill

**Rule:** Before studying any other performance topic, learn to measure the performance of your application end-to-end.  
**Why:** Without measurement you cannot know which performance lessons apply; other people's bottlenecks are not necessarily yours.  
**Reference:** Chapter 3, pp. 9-20  

### 3.4 Use benchmark/ips for microbenchmarks

**Rule:** Reach for the benchmark/ips gem when comparing two or more small snippets of Ruby on an iterations-per-second basis.  
**Why:** benchmark/ips auto-sizes the run so you compare alternatives fairly without picking an arbitrary iteration count like the stdlib Benchmark module.  
**Reference:** Chapter 3, pp. 9-20  
**Example:**

```ruby
require "benchmark/ips"
Benchmark.ips do |x|
  x.report("faster alternative") { test.fast }
  x.report("current code") { test.slow }
  x.compare!
end
```

### 3.5 Validate microbenchmarks with macro measurement

**Rule:** After a microbenchmark suggests a speedup, run a larger, realistic macro benchmark (for example, `time` on the whole operation) to confirm the change actually matters.  
**Why:** A microbenchmark that shows 10x can still be meaningless inside a larger program if the hot line accounts for a tiny share of total time.  
**Reference:** Chapter 3, pp. 9-20  

### 3.6 Know when to benchmark vs profile

**Rule:** Use a benchmark when you need a single comparable score between alternatives; use a profiler when you need to see where time is spent inside a real program.  
**Why:** Benchmarks put contrived code on equal footing; profiles account for all the sub-steps of real-world code and reveal which lines are actually on the hot path.  
**Reference:** Chapter 3, pp. 9-20  

## Chapter 4: The Business Case for Performance

### 4.1 Quantify performance costs in dollars, not seconds

**Rule:** Translate every performance cost into dollars, revenue, or traffic before presenting it to non-technical stakeholders.  
**Why:** Business owners respond to numbers; framing performance in seconds keeps the conversation inside engineering and loses to feature work.  
**Reference:** Chapter 4, pp. 21-29  

### 4.2 Treat slowdowns like partial outages

**Rule:** Account for the business cost of slowdowns and flaky third parties the same way you account for full downtime, including any fallback and timeout behavior.  
**Why:** TRAC Research found organizations lose about twice as much revenue from slowdowns as from outages, and uptime monitors usually miss them.  
**Reference:** Chapter 4, pp. 21-29  

### 4.3 Set a front-end load time budget

**Rule:** Agree as a team on a maximum front-end load time for metrics like DOMContentLoaded and window.load, record the number publicly, and treat violations as bugs.  
**Why:** Research shows ~2% conversion change per second at Fortune 500 scale and 7-10% at SMB scale; a shared budget turns front-end speed into an enforceable requirement.  
**Reference:** Chapter 4, pp. 21-29  

### 4.4 Set a Maximum Average Response Time (MART) and a 95th percentile target

**Rule:** Agree on a maximum average response time and a maximum 95th percentile response time for your server, and quantify the cost of exceeding them.  
**Why:** Load times follow a power-law, not a normal distribution, so capturing the long tail is as important as the average.  
**Reference:** Chapter 4, pp. 21-29  

### 4.5 Set a page weight budget based on audience bandwidth

**Rule:** Set a page weight budget equal to roughly half of `projected user bandwidth in MB/s / load time budget in seconds`, using real regional and mobile bandwidth averages.  
**Why:** Network utilization is never 100%, and mobile users have far less bandwidth (Akamai ~0.5 MB/s US mobile, ~0.1875 MB/s worldwide mobile), so naive size/bandwidth math is too optimistic.  
**Reference:** Chapter 4, pp. 21-29  

### 4.6 Quantify third-party integration costs before accepting them

**Rule:** Before adding a third-party script or service, measure its impact on your load time budget and weigh its projected business value against expected downtime/slowdown costs.  
**Why:** Marketing rarely accounts for the load-time and uptime cost of third-party tags; typical providers deliver only 99% uptime and 95% full-speed availability.  
**Reference:** Chapter 4, pp. 21-29  

### 4.7 Set aggressive timeouts around third-party dependencies

**Rule:** Configure aggressive timeouts and defensive error handling around every third-party integration, and simulate downtime to confirm your page still loads.  
**Why:** A slow or unreachable third party can block the browser for seconds and effectively take your site down.  
**Reference:** Chapter 4, pp. 21-29  

### 4.8 Add automated performance and page weight tests to CI

**Rule:** Treat performance and page weight like any other testable behavior and run automated tests for them in CI.  
**Why:** Without automated checks, performance drifts silently as new features and dependencies are added.  
**Reference:** Chapter 4, pp. 21-29  

## Chapter 5: Profiling with Ruby-Prof and Stackprof

### 5.1 Follow the measure-profile-benchmark-experiment loop

**Rule:** Diagnose performance in this order: monitor metrics, profile to locate the bottleneck, establish a reasonable benchmark, then experiment with and benchmark alternatives.  
**Why:** Profilers are never 100% accurate, so always re-benchmark and re-profile after each change to confirm the hypothesis.  
**Reference:** Chapter 5, pp. 30-45  

### 5.2 Default to wall-clock time for profiling

**Rule:** Use wall time as your default profiler mode for typical Ruby code, but switch to CPU or process time when I/O variability would otherwise dominate the results.  
**Why:** Wall time is the most realistic for Ruby code that doesn't do heavy I/O; it becomes misleading when I/O wait times swamp actual execution.  
**Reference:** Chapter 5, pp. 30-45  

### 5.3 Use ruby-prof in development, sampling profilers in production

**Rule:** Use a tracing profiler like ruby-prof during development and reserve sampling profilers like stackprof for production, since tracing adds 2-3x overhead.  
**Why:** Tracing profilers are accurate but far too expensive for production; sampling trades some accuracy for low enough overhead to be safe.  
**Reference:** Chapter 5, pp. 30-45  

### 5.4 Start profiler analysis from the largest %self

**Rule:** When reading a profile, start with the biggest `%self` entries and work downward to find the code consuming the most time on its own.  
**Why:** %self is the percentage of total time spent in the method excluding its children, so the largest values point directly at optimizable hotspots.  
**Reference:** Chapter 5, pp. 30-45  
**Example:**

```ruby
%self  total  self   wait   child  calls     name
17.22  19.12  12.78  0.000  6.340  13182869  Fixnum#==
 8.54   6.34   6.34  0.000  0.000  13182869  BasicObject#==
```

### 5.5 Isolate code under profile to what you care about

**Rule:** When writing a benchmark or profile, keep only the code you want to measure inside the timed block (no extra setup or allocations).  
**Why:** Work done inside the loop (generating arrays, sizing collections) inflates results and makes comparisons meaningless.  
**Reference:** Chapter 5, pp. 30-45  
**Example:**

```ruby
SORTED_ARRAY = Array.new(10_000) { rand(100_000) }.sort!
array_size = SORTED_ARRAY.size
Benchmark.ips do |x|
  x.report("bsearch1") { bsearch1(SORTED_ARRAY, rand(array_size)) }
  x.report("bsearch2") { bsearch2(SORTED_ARRAY, rand(array_size)) }
  x.compare!
end
```

### 5.6 Profile outside the Rack request/response cycle with ruby-prof

**Rule:** Reach for ruby-prof when you need to profile code that isn't a single HTTP request, such as a test suite, boot sequence, or standalone library.  
**Why:** For single web requests rack-mini-profiler is usually easier; ruby-prof earns its cost when the code under test isn't a Rack app.  
**Reference:** Chapter 5, pp. 30-45  

## Chapter 6: rack-mini-profiler - the Secret Weapon

### 6.1 Run rack-mini-profiler in production

**Rule:** Install rack-mini-profiler in production and gate it behind admin authorization or a URL parameter so you can profile real production traffic.  
**Why:** Development-mode profiling is unrepresentative (code reloading, different data, different hardware); rack-mini-profiler is designed to run safely in production.  
**Reference:** Chapter 6, pp. 46-60  
**Example:**

```ruby
# application_controller.rb
before_action :check_rack_mini_profiler

def check_rack_mini_profiler
  if params[:rmp]
    Rack::MiniProfiler.authorize_request
  end
end
```

### 6.2 Use the memory store for rack-mini-profiler in production

**Rule:** Configure rack-mini-profiler's storage to Rack::MiniProfiler::MemoryStore in production instead of the default filesystem store.  
**Why:** The filesystem store is slow; storing profile data in memory keeps overhead low on live traffic.  
**Reference:** Chapter 6, pp. 46-60  
**Example:**

```ruby
Rack::MiniProfiler.config.storage = Rack::MiniProfiler::MemoryStore
```

### 6.3 Run your app locally in production mode when profiling

**Rule:** Boot Rails with `RAILS_ENV=production` locally (after precompiling assets and pointing at a safe database) whenever you want realistic profiling results.  
**Why:** Development mode is typically 3-5x slower due to class reloading and asset recompilation, which distorts profiles beyond usefulness.  
**Reference:** Chapter 6, pp. 46-60  
**Example:**

```ruby
RAILS_ENV=production rails db:reset # CAREFUL!
RAILS_ENV=production rails assets:precompile
RAILS_ENV=production SECRET_KEY_BASE=test rails s
```

### 6.4 Audit SQL query count on every page

**Rule:** Use rack-mini-profiler to audit how many SQL queries each page generates; investigate any page that issues more than about a dozen queries or repeats queries to the same table.  
**Why:** Simple pages should fire only a handful of queries; high counts and repeated queries to the same table are the typical signature of N+1 problems.  
**Reference:** Chapter 6, pp. 46-60  

### 6.5 Use trace-exceptions to find silent exception abuse

**Rule:** Periodically append `?pp=trace-exceptions` to your URLs in rack-mini-profiler to confirm that no exceptions are being raised and rescued during normal requests.  
**Why:** Raising an exception in Ruby is up to 32x slower than a branch; third-party gems sometimes silently raise and rescue on every request.  
**Reference:** Chapter 6, pp. 46-60  

### 6.6 Build a reusable production-like local mode

**Rule:** Add a dedicated configuration (for example, a PROFILE environment variable that flips settings in config/environments/development.rb) so you can run production-like mode on demand.  
**Why:** Profiling is only useful when the local environment resembles production; automating the switch makes you actually use it.  
**Reference:** Chapter 6, pp. 46-60  

## Chapter 7: Profiling Ruby Memory Usage

### 7.1 Audit your Gemfile with derailed bundle:mem

**Rule:** Run `bundle exec derailed bundle:mem` periodically to see how much memory each gem costs at require time and substitute bloated gems for lighter alternatives.  
**Why:** derailed's TOP output should be around 50-60 MB for a typical app; gems like old mime-types can silently cost tens of MB.  
**Reference:** Chapter 7, pp. 61-74  
**Example:**

```ruby
bundle exec derailed bundle:mem
# TOP: 75.8516 MiB
# delayed_job: 18.5234 MiB
# mime/types: 14.7344 MiB
```

### 7.2 Pin mime-types to the columnar layout

**Rule:** Require mime-types via the columnar layout (or pin to >= 3.0) to reclaim ~20-30 MB of memory across most Rails apps.  
**Why:** Older mime-types stored types inefficiently; Richard Schneeman's fix was merged in 2.6 but many gems still pull in the old layout transitively.  
**Reference:** Chapter 7, pp. 61-74  
**Example:**

```ruby
# Gemfile
gem "mime-types", "~> 2.6", require: "mime/types/columnar"
```

### 7.3 Use memory_profiler for non-Rack code

**Rule:** Reach for the memory_profiler gem when profiling memory for background jobs or other non-Rack scenarios; let rack-mini-profiler or derailed use it for you in Rack apps.  
**Why:** memory_profiler can wrap an arbitrary block and attribute allocations back to a file and line, which most rack-only tooling cannot.  
**Reference:** Chapter 7, pp. 61-74  
**Example:**

```ruby
require "memory_profiler"
report = MemoryProfiler.report do
  # run your code here
end
report.pretty_print
```

### 7.4 Prefer require "objspace" only in development

**Rule:** Only require the extended ObjectSpace introspection APIs in development; never in production.  
**Why:** Loading objspace adds tracing that slows any production application to a crawl.  
**Reference:** Chapter 7, pp. 61-74  

### 7.5 Track minor/major GC counts to explain latency spikes

**Rule:** Use GC.count, GC.stat, or a small Rack middleware around requests/jobs to confirm whether garbage collection is actually running during the work you are measuring.  
**Why:** GC.count and GC.stat have essentially zero overhead, unlike GC::Profiler, and let you correlate garbage collection with request latency.  
**Reference:** Chapter 7, pp. 61-74  

## Chapter 8: Performance Testing

### 8.1 Start performance tests from your most-trafficked entry page

**Rule:** Begin your performance test suite with the page real users land on (check analytics, not assumptions) and capture server time plus DOMContentLoaded/load.  
**Why:** About 50% of any given request runs the same shared code path (webserver, middleware, config), so one well-chosen integration test already covers a large portion of the app.  
**Reference:** Chapter 8, pp. 75-84  

### 8.2 Keep a benchmarks/ folder for performance-critical code

**Rule:** Add a dedicated benchmarks folder with assertion-free benchmark scripts for critical algorithms and run them against branches as a change lands.  
**Why:** A shared set of benchmarks gives the whole team a common baseline when discussing micro-performance changes, as jekyll and dalli both do.  
**Reference:** Chapter 8, pp. 75-84  

### 8.3 Benchmark with production-size data

**Rule:** Run performance benchmarks against a database that mirrors production size, using either a copy of production or a sizable seed/anonymizer script.  
**Why:** Queries that return 10 rows locally often return hundreds of thousands in production; benchmarks without real volumes miss those slowdowns.  
**Reference:** Chapter 8, pp. 75-84  

### 8.4 Run performance tests separately from unit/integration tests

**Rule:** Isolate performance acceptance tests from your normal unit/integration suite and allow retries instead of hard-failing the build.  
**Why:** Performance tests are inherently non-deterministic (network, CPU contention), so hard pass/fail thresholds produce noisy failures.  
**Reference:** Chapter 8, pp. 75-84  

### 8.5 Use wrk or ab for a 'poor man's' performance test

**Rule:** Run a local load test with `wrk` or Apache Bench, using concurrency that roughly matches production, and convert the output into a pass/fail check in CI.  
**Why:** wrk and ab require only a production-like server, cost nothing, and can be scripted into any CI pipeline.  
**Reference:** Chapter 8, pp. 75-84  
**Example:**

```ruby
wrk -c 100 -t 4 -d 10 --latency http://localhost:3000
```

## Chapter 9: Little's Law

### 9.1 Use Little's Law when sizing application instances

**Rule:** Estimate required application instances with Little's Law: instances ≈ arrival rate × average response time, using seconds for time.  
**Why:** Many apps are over-scaled because developers have no feel for how many requests per second an instance can actually serve.  
**Reference:** Chapter 9, pp. 85-89  
**Example:**

```ruby
# 1 req/sec * 0.3s avg response = 0.3 instances required
# 3 instances available / 0.3s = 10 req/sec theoretical max
```

### 9.2 Target 25-50% utilization per application instance

**Rule:** Provision enough application instances that you normally use 25-50% of the theoretical Little's Law capacity; going higher leaves no headroom for spikes.  
**Why:** Running at 100% of theoretical capacity was part of what hurt Twitter in 2007, while healthier companies like Envato were at ~37%.  
**Reference:** Chapter 9, pp. 85-89  

### 9.3 Cap 95th percentile at 4x the average response time

**Rule:** Across the app, keep the 95th percentile response time within a 4:1 ratio of the average, and keep any single controller's average within 4x the overall app average.  
**Why:** Little's Law fails when response times vary widely, so predictable response times are a prerequisite for predictable scaling.  
**Reference:** Chapter 9, pp. 85-89  
**Example:**

```ruby
# 4s p95 / 1s avg => slow but OK
# 10s p95 / 1s avg => bad
```

### 9.4 Push variable work to background jobs to tame p95

**Rule:** Aggressively move variable-length work into Sidekiq, DelayedJob, or similar to keep 95th percentile response times bounded.  
**Why:** You are only as scalable as your slowest responses when response times are variable; backgrounding removes the variability from the web path.  
**Reference:** Chapter 9, pp. 85-89  

### 9.5 Use queue time, not response time, as your scale-up signal

**Rule:** Scale application instances when requests spend significant time waiting in the queue (roughly >10 ms) rather than when overall response times rise.  
**Why:** Adding instances cannot make Ruby run faster; it only reduces time spent waiting for a free instance.  
**Reference:** Chapter 9, pp. 85-89  

## Chapter 10: Performance Monitoring with New Relic

### 10.1 Run a production performance monitor

**Rule:** Install a production performance monitoring tool such as New Relic, Skylight, Scout, or Datadog on every serious Ruby application.  
**Why:** Local measurements cannot simulate production data sizes, network latency, caching behavior, or shared hardware, so you need live instrumentation.  
**Reference:** Chapter 10, pp. 90-101  

### 10.2 Look at at least a week of response-time history

**Rule:** Open New Relic (or equivalent) on the longest timeframe available—at least a week, ideally a month—when forming an overall picture of the app's health.  
**Why:** Short windows hide slow regressions, deploy-correlated changes, and daily patterns in traffic.  
**Reference:** Chapter 10, pp. 90-101  

### 10.3 Apply 80/20 to transactions: fix the top 5

**Rule:** In the transactions view, sort by most time consuming and focus on the top 5 worst offenders rather than combing the entire codebase.  
**Why:** Most Ruby apps spend roughly 80% of their time in 20% of their controllers; halving the worst ones is effectively free scale.  
**Reference:** Chapter 10, pp. 90-101  

### 10.4 Remove synchronous external API calls from requests

**Rule:** Avoid blocking on third-party HTTP calls during a web request; move them to a background worker that refreshes a cached result on a schedule.  
**Why:** External calls block the Ruby process on the network and typically add 200-500 ms average (with huge p95 tails) to the user's response.  
**Reference:** Chapter 10, pp. 90-101  

### 10.5 Guard external services with a circuit breaker

**Rule:** Wrap unreliable external services in a circuit breaker and enforce an aggressive timeout (such as 5 seconds) to protect upstream capacity.  
**Why:** When third parties degrade, repeated requests stack up and magnify the outage; a circuit breaker fails fast instead.  
**Reference:** Chapter 10, pp. 90-101  

### 10.6 Prioritize browser metrics over server time

**Rule:** When the backend is fast or average, pay attention first to Real-User Monitoring metrics like DOMContentLoaded and load rather than drilling deeper into the backend.  
**Why:** Server response time is typically only ~10% of the end-user experience; most perceptible slowness lives in DOM processing and page rendering.  
**Reference:** Chapter 10, pp. 90-101  

## Chapter 11: Chrome Timeline, Your Front-end Profiler

### 11.1 Profile front-end load with Chrome Timeline

**Rule:** Diagnose slow page loads by hard-refreshing with the Chrome DevTools Performance/Timeline tab open and inspecting the Idle / Loading / Scripting / Rendering breakdown.  
**Why:** Chrome Timeline gives a millisecond-by-millisecond flamegraph of the entire page load, exposing parsing, layout, and scripting costs that server metrics cannot.  
**Reference:** Chapter 11, pp. 102-115  

### 11.2 Disable extensions while profiling in Chrome

**Rule:** Turn off browser extensions (or use an incognito profile) before capturing Chrome Timeline data for performance work.  
**Why:** Extensions that modify the page add entries to your timeline and pollute the profile.  
**Reference:** Chapter 11, pp. 102-115  

### 11.3 Serve assets over a single domain with a CDN and HTTP/2

**Rule:** Serve all assets from one domain behind a CDN that supports HTTP/2; asset subdomains and sharding are no longer worthwhile.  
**Why:** HTTP/2 multiplexes requests over one connection and benefits from reusing the warm TLS session; extra hosts add DNS, TCP, and TLS handshakes.  
**Reference:** Chapter 11, pp. 102-115  

### 11.4 Decorate every external script with async and defer

**Rule:** Every script tag with a `src` attribute should carry both `async` and `defer`, including analytics, ads, and other third-party tags.  
**Why:** Unmarked external scripts block the parser until they download and execute; async keeps them off the rendering critical path and defer gives IE<=9 a workable fallback.  
**Reference:** Chapter 11, pp. 102-115  
**Example:**

```ruby
<script async defer src="/assets/application.js"></script>
```

### 11.5 Avoid async script-injection snippets

**Rule:** Do not use `document.createElement('script')` / async injection; convert such snippets into regular script tags with async/defer attributes.  
**Why:** Browser preloaders cannot see scripts that are created by executing JavaScript, so injected scripts load late in the document.  
**Reference:** Chapter 11, pp. 102-115  

### 11.6 Put CSS before JavaScript in the document

**Rule:** If a non-async external script must remain in the page, place every external CSS tag above it in the source order.  
**Why:** External CSS does not block the parser the way external JS does, so downloading CSS first keeps requests flowing while the browser waits for JS.  
**Reference:** Chapter 11, pp. 102-115  

### 11.7 Minimize JavaScript on every page load

**Rule:** Ship as little JavaScript as possible; prefer deleting code over compressing it when trying to speed up page loads.  
**Why:** A cached JavaScript download is free, but parsing and executing the same JS happens on every page load, regardless of compression.  
**Reference:** Chapter 11, pp. 102-115  

### 11.8 Minimize $(document).ready handlers

**Rule:** Prefer event delegation and a DOM-preserving navigation model (Turbo or a SPA framework) over adding many handlers to `$(document).ready`.  
**Why:** Every additional ready handler delays DOMContentLoaded on every navigation in a classic server-rendered app.  
**Reference:** Chapter 11, pp. 102-115  

## Chapter 12: The Optimal Head Tag

### 12.1 Specify character encoding via HTTP headers when possible

**Rule:** Declare content encoding in the HTTP `Content-Type` header; fall back to `<meta charset="utf-8">` as the very first element inside `<head>`.  
**Why:** Setting encoding in the header avoids restarting the parser when the browser guesses a different encoding, which is the slowest case.  
**Reference:** Chapter 12, pp. 116-127  

### 12.2 Put X-UA-Compatible as high as possible

**Rule:** If you must support IE 9 or lower, send `X-UA-Compatible` via an HTTP header, or put the meta tag within the first 4 KB of the response.  
**Why:** IE10+ speculatively prescans the first 4 KB; a later X-UA-Compatible tag forces rendering to stop and restart.  
**Reference:** Chapter 12, pp. 116-127  

### 12.3 Place the viewport meta tag directly after encoding

**Rule:** Put `<meta name="viewport" ...>` right after any encoding/compat tags and always before any stylesheet links.  
**Why:** Browsers translate the viewport meta into a layout rule; putting it after stylesheets triggers a full-document reflow and FOUC.  
**Reference:** Chapter 12, pp. 116-127  
**Example:**

```ruby
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
```

### 12.4 Concatenate site stylesheets and scripts

**Rule:** Concatenate all of your application's first-party stylesheets and scripts into a single CSS and JS file per page.  
**Why:** Each sub-resource opens a new TCP connection (capped at ~6 per domain), so many small files add latency and TLS overhead on HTTP/1.x.  
**Reference:** Chapter 12, pp. 116-127  

### 12.5 Mark non-critical scripts async defer

**Rule:** Add `async defer` to every script tag that is not required for rendering, so older IE still defers and modern browsers run async.  
**Why:** async removes scripts from the parser's blocking path; defer provides backward compatibility with IE9 and below.  
**Reference:** Chapter 12, pp. 116-127  
**Example:**

```ruby
<script async defer src="//cdn.example.com/tracker.js"></script>
```

### 12.6 Put stylesheets before blocking script tags

**Rule:** Any remaining non-async script tag must come after the application's stylesheet links.  
**Why:** If CSS follows a blocking script, the browser cannot start using it for rendering until the script has downloaded and executed.  
**Reference:** Chapter 12, pp. 116-127  
**Example:**

```ruby
<head>
  <link rel="stylesheet" media="screen" href="/assets/application.css">
  <script src="//use.typekit.net/abcde.js"></script>
</head>
```

### 12.7 Do not inline all CSS on large pages

**Rule:** Only consider inlining all CSS when the total is roughly 50 KB or less; otherwise keep CSS external and let the browser cache it.  
**Why:** Inlining hurts window.load and removes caching benefits; figuring out per-page critical CSS is high-effort in framework-heavy designs.  
**Reference:** Chapter 12, pp. 116-127  

## Chapter 13: Resource Hints and Fighting Page Weight

### 13.1 Reduce connections before worrying about page weight

**Rule:** Focus on reducing the number of connections your page needs (especially cross-origin ones) before chasing page weight reductions.  
**Why:** Typical HTTPS connections require ~5.5 round-trips and 150+ ms of setup; on HTTP/1.x, opening new connections dominates bandwidth as the limiting factor.  
**Reference:** Chapter 13, pp. 128-142  

### 13.2 Do not rely on 3rd-party CDNs for JS/CSS caching

**Rule:** Bundle libraries like jQuery into your own application.js rather than hoping users already have them cached from another public CDN.  
**Why:** Mobile browser caches are small (100-500 MB, LRU) and cross-site hits are rare; the cold-cache case adds a new cross-origin connection and latency.  
**Reference:** Chapter 13, pp. 128-142  

### 13.3 Use preconnect for script-injected or dynamic origins

**Rule:** Add `<link rel="preconnect">` hints for origins you will load late (for example, script-injected tags) so DNS/TCP/TLS can complete in parallel with the document.  
**Why:** preconnect can save up to 5 round-trips (DNS + TCP + TLS) per origin, which is where most perceived latency lives in cross-origin resources.  
**Reference:** Chapter 13, pp. 128-142  
**Example:**

```ruby
<link rel="preconnect" href="//example.com">
```

### 13.4 Prefer preconnect over dns-prefetch

**Rule:** Use `preconnect` rather than `dns-prefetch` for new origins; reach for dns-prefetch only when preconnect is unavailable.  
**Why:** preconnect resolves DNS and also opens the TCP/TLS connection, so it does everything dns-prefetch does plus more.  
**Reference:** Chapter 13, pp. 128-142  

### 13.5 Prefetch resources you expect on the next navigation

**Rule:** Use `<link rel="prefetch">` for resources that the user is likely to need on the next page (paginated results, next image in a gallery, etc.).  
**Why:** prefetch downloads a resource at low priority so it is in the cache when the next navigation happens, hiding the latency completely.  
**Reference:** Chapter 13, pp. 128-142  
**Example:**

```ruby
<link rel="prefetch" href="//example.com/search?q=test&page=2">
```

### 13.6 Treat HTTP caching as mandatory but unreliable

**Rule:** Always set sensible HTTP caching headers, but do not design the app assuming a particular resource will be cached on the client.  
**Why:** Caches are small and LRU-evicted, and in-app browsers often bypass the full system cache entirely.  
**Reference:** Chapter 13, pp. 128-142  

## Chapter 14: WebFonts, Design's Double-Edged Sword

### 14.1 Keep total WebFont download under 100 KB

**Rule:** Audit WebFont downloads with DevTools and keep the total below about 100 KB per page by trimming weights, styles, and character ranges.  
**Why:** On Rubygems.org, 72% of a 600 KB page was fonts; that size pushes time-to-text-paint well past 7 seconds on average worldwide connections.  
**Reference:** Chapter 14, pp. 143-156  

### 14.2 Use WebFonts only for headers, not body copy

**Rule:** Use WebFonts in headings only; fall back to the system sans-serif stack (Helvetica/Arial) for body text.  
**Why:** Body text requires several weights/styles (regular, bold, italic, bold italic) and those differences are imperceptible to most readers at ~14px.  
**Reference:** Chapter 14, pp. 143-156  

### 14.3 Prefer Google Fonts for most projects

**Rule:** Use Google Fonts as your default WebFont provider instead of rolling your own hosting when the design allows it.  
**Why:** Google Fonts serves per-UA optimized formats, strips font hinting for non-Windows users, supports unicode-range, and does not block rendering with JS.  
**Reference:** Chapter 14, pp. 143-156  

### 14.4 Never place font-loading JS above your stylesheet

**Rule:** Place your site's stylesheet above any font-loader script (Typekit, webfont.js, etc.) in the head.  
**Why:** A font-loader above the stylesheet can block parsing of your own CSS if the font provider is slow or down, leaving users on a blank page.  
**Reference:** Chapter 14, pp. 143-156  
**Example:**

```ruby
<head>
  <%= stylesheet_link_tag("application") %>
  <script src="//use.typekit.net/omu5dik.js"></script>
  <script>try { Typekit.load(); } catch(e) {}</script>
</head>
```

### 14.5 Use webfont.js (or FontFaceObserver) only when needed

**Rule:** Only pull in webfont.js or FontFaceObserver when you specifically need FOUC control or expect font downloads above the browser's ~3 s threshold.  
**Why:** Adding JS to load fonts is slower than the browser's native font loading for modern browsers; the gain is in controlling fallback behavior, not speed.  
**Reference:** Chapter 14, pp. 143-156  

## Chapter 15: HTTP/2 and You

### 15.1 Front Rails with an HTTP/2-capable CDN

**Rule:** Serve your Rails application through an HTTP/2-capable CDN (Cloudflare is the easiest) by setting `config.asset_host`.  
**Why:** Rack is still HTTP/1.1 only, but terminating HTTP/2 at the CDN gives you header compression, multiplexing, and stream prioritization without any app changes.  
**Reference:** Chapter 15, pp. 157-165  

### 15.2 Enable HTTP/2 on your reverse proxy

**Rule:** When using NGINX (≥ 1.9.5) or Apache (mod_http2 in 2.4.17+), turn HTTP/2 on in the reverse-proxy configuration.  
**Why:** Even without touching Rack, an HTTP/2 front-end terminates multiplexing and compression before requests reach Ruby.  
**Reference:** Chapter 15, pp. 157-165  

### 15.3 Retire domain sharding when moving to HTTP/2

**Rule:** Stop splitting assets across subdomains once HTTP/2 is in use; serve all static resources from the same origin as your app.  
**Why:** HTTP/2 multiplexes all resources over one connection; sharding forces extra TLS handshakes and can cause the network congestion that Etsy measured as ~1.5 s slower loads.  
**Reference:** Chapter 15, pp. 157-165  

## Chapter 16: Fast JavaScript for Rails Developers

### 16.1 Understand parser blocking is the primary JS cost

**Rule:** Focus JavaScript optimization on how script tags block the parser, not how they affect network connection pools.  
**Why:** Modern browsers allow six parallel connections, so the parser-blocking effect of non-async scripts matters far more than network-slot blocking.  
**Reference:** Chapter 16, pp. 166-176  

### 16.2 Do not script-inject external tags

**Rule:** Replace any 'async injection' snippet (for example, Google Analytics' classic loader) with a plain `<script async defer src="…">` tag.  
**Why:** Browser preloaders are essentially regex scanners and cannot see scripts added via `document.createElement`, so injected scripts always start late.  
**Reference:** Chapter 16, pp. 166-176  

### 16.3 Pick async vs defer intentionally

**Rule:** Use `defer` for scripts that can wait, `async` (with `defer` as fallback) for analytics-style scripts that should run ASAP, and neither for scripts required for the page to render.  
**Why:** async runs as soon as the script downloads (delaying DOMContentLoaded if it arrives in time); defer runs after DOMContentLoaded in declaration order.  
**Reference:** Chapter 16, pp. 166-176  
**Example:**

```ruby
<script async defer src="//example.com/analytics.js"></script>
```

### 16.4 Prefer async/defer over scripts at the bottom

**Rule:** Replace 'scripts at the end of body' with `async defer` script tags in the head when possible.  
**Why:** Scripts at the bottom still block DOMContentLoaded and are incompatible with Turbo, which assumes scripts live in the head.  
**Reference:** Chapter 16, pp. 166-176  

### 16.5 Concatenate JavaScript on HTTP/1.x

**Rule:** On HTTP/1.x, serve a single application.js rather than many small scripts from the same domain.  
**Why:** Each additional script triggers network blocking beyond the browser's 6-connection limit; HTTP/2 obviates this.  
**Reference:** Chapter 16, pp. 166-176  

### 16.6 Memoize repeated DOM lookups

**Rule:** Cache DOM/jQuery lookups in a local variable instead of re-evaluating the same selector multiple times, especially inside event/scroll handlers.  
**Why:** Selector evaluation costs real time, and repeated selectors are a common and easy source of layout and CPU work.  
**Reference:** Chapter 16, pp. 166-176  
**Example:**

```ruby
var $thing = $("#some .complicated .selector");
$thing.addClass("whoops");
$thing.removeClass("ouch");
```

### 16.7 Keep pages under a few thousand DOM elements

**Rule:** Aim to keep each page under roughly 5,000 DOM nodes; count with `document.getElementsByTagName('*').length`.  
**Why:** Large, deeply nested DOMs slow selectors and reflows, and Turbo especially struggles when the DOM is enormous.  
**Reference:** Chapter 16, pp. 166-176  

### 16.8 Adopt Turbo or a SPA framework for navigation

**Rule:** Use Turbo (or a SPA framework) to preserve the DOM between navigations instead of reconstructing everything on every link click.  
**Why:** Discarding the DOM, CSSOM, and JS VM on every link click is the biggest single cost in classic Rails front-ends.  
**Reference:** Chapter 16, pp. 166-176  

### 16.9 Use event delegation on the document

**Rule:** Attach handlers via delegation to a stable ancestor (often `document`) instead of binding directly to each element in `$(document).ready`.  
**Why:** Delegated handlers attach immediately, are async-safe, and automatically cover elements added or removed later.  
**Reference:** Chapter 16, pp. 166-176  
**Example:**

```ruby
$(document).on("click", "#myID", function() { ... });
```

### 16.10 Check Chrome Timeline for layout thrash

**Rule:** Watch for the red 'layout thrash' flags in Chrome Timeline and minimize DOM reads/writes that trigger repeated layout recomputations.  
**Why:** Full-document reflows are often the dominant non-JS cost on interactive pages, and Chrome highlights them explicitly.  
**Reference:** Chapter 16, pp. 166-176  

## Chapter 17: HTTP Caching

### 17.1 Set long max-age for fingerprinted assets

**Rule:** Use `Cache-Control: public, max-age=31536000` (one year) for fingerprinted static assets served from Rails or the asset pipeline.  
**Why:** Digests make filenames unique per version, so there is no cost to caching for a year; shorter lifetimes only cause needless revalidations.  
**Reference:** Chapter 17, pp. 177-188  
**Example:**

```ruby
config.public_file_server.headers = { "Cache-Control" => "public, max-age=31536000" }
config.asset_host = "mycdn.com"
```

### 17.2 Use ETags for dynamic/digest-less resources

**Rule:** Use strong ETags with a short max-age for non-fingerprinted assets or dynamic endpoints to support revalidation without re-downloads.  
**Why:** A good ETag lets the server answer 304 Not Modified without regenerating the body.  
**Reference:** Chapter 17, pp. 177-188  
**Example:**

```ruby
Cache-Control: max-age=300
ETag: "686897696a7c876b7e"
```

### 17.3 Cache HTML only when CSRF is disabled

**Rule:** Do not enable HTTP caching for HTML documents that embed per-session CSRF tokens; reserve HTTP caching for assets and JSON APIs.  
**Why:** Rails' CSRF tokens change on every request, which defeats HTTP caching; APIs and token-less pages can still benefit.  
**Reference:** Chapter 17, pp. 177-188  

### 17.4 Mark user-specific responses with Cache-Control: private

**Rule:** Use `Cache-Control: private` on responses tied to a specific user, and `no-store` for truly sensitive payloads (passwords, full PANs).  
**Why:** `private` keeps responses out of shared caches; `no-store` prevents any caching at all, including in the browser.  
**Reference:** Chapter 17, pp. 177-188  

### 17.5 Use fresh_when / stale? on expensive JSON endpoints

**Rule:** For JSON endpoints that serve infrequently changing data, use Rails' `fresh_when`/`stale?` with a lightweight `last_modified` query to skip work on revalidation.  
**Why:** ActiveRecord lazily loads results, so checking `maximum(:updated_at)` is cheap and often lets you return 304 without firing the big query.  
**Reference:** Chapter 17, pp. 177-188  
**Example:**

```ruby
def show
  @timeline = user.timeline
  fresh_when last_modified: @timeline.microposts.maximum(:updated_at)
end
```

### 17.6 Ensure HTTP API clients have response caches

**Rule:** When you run an HTTP API, verify that clients use an HTTP library with a response cache (Faraday with faraday-http-cache or Typhoeus) so your cache headers actually help.  
**Why:** Most Ruby HTTP clients (rest-client, Net::HTTP) ignore cache headers entirely, so your API gets hit on every call regardless of max-age.  
**Reference:** Chapter 17, pp. 177-188  

### 17.7 Split high-churn bundles from low-churn libraries

**Rule:** Consider splitting application.js/application.css into 2-3 files (for example, `libraries.js` for vendored code and `application.js` for your own) so vendored code keeps a warm cache across deploys.  
**Why:** If app code churns dozens of times per week and vendored libraries change monthly, keeping them in one bundle invalidates the whole cache on every deploy.  
**Reference:** Chapter 17, pp. 177-188  

## Chapter 18: Bloat Management

### 18.1 Beware large, one-shot allocations

**Rule:** Avoid operations that allocate tens or hundreds of MB at once (large `all` queries, whole-file reads, huge views); break work into streams or batches.  
**Why:** Ruby requests memory from the OS eagerly but releases it slowly, so a single spike in allocations becomes long-lived bloat.  
**Reference:** Chapter 18, pp. 189-199  
**Example:**

```ruby
file = File.open("myfile.txt")
until file.eof?
  do_some_work(file.gets)
end
```

### 18.2 Stream large I/O instead of reading wholesale

**Rule:** When reading or writing large files, use streaming or batched APIs so only one chunk lives in memory at a time.  
**Why:** Loading a 1M-line file with `File.read` forces Ruby to keep the whole string resident, often doubling or tripling RSS permanently.  
**Reference:** Chapter 18, pp. 189-199  

### 18.3 Use Oink or ps to find memory-hungry requests

**Rule:** Run Oink (or sample RSS with ps between requests) to find controllers and background jobs that grow process memory the most.  
**Why:** Most bloat is caused by a small number of actions; per-request memory metrics surface them without heap dumps.  
**Reference:** Chapter 18, pp. 189-199  

### 18.4 Strip unused or bloated gems from the Gemfile

**Rule:** Audit the Gemfile with `derailed_benchmarks` and remove or replace any gem whose `require` memory cost is disproportionate to the value it provides.  
**Why:** Gems like old mime-types or unused Coffeescript/SASS gems can easily cost 10-20 MB per process before you serve a single request.  
**Reference:** Chapter 18, pp. 189-199  

### 18.5 Leave GC parameters at their defaults

**Rule:** Do not hand-tune `RUBY_GC_*` variables unless you have measured the exact limit you are hitting; reset them whenever you upgrade Ruby.  
**Why:** Ruby's GC has changed substantially between 2.x versions; settings that helped on 2.1 can make 2.3+ worse.  
**Reference:** Chapter 18, pp. 189-199  

## Chapter 19: Memory Leaks

### 19.1 Rule out bloat before chasing leaks

**Rule:** Before concluding you have a memory leak, confirm it is not bloat by letting processes run undisturbed for 24 hours with fewer workers and more headroom.  
**Why:** Most suspected leaks are really bloat that would level off within hours if worker-killers and restarts did not interfere.  
**Reference:** Chapter 19, pp. 200-211  

### 19.2 Keep a long-running production memory log

**Rule:** Record production memory usage over weeks or months (via New Relic's Ruby VMs view or equivalent), not just Heroku's 24-hour window.  
**Why:** Long-term graphs let you correlate slow growth with a specific deploy or gem upgrade, which is far cheaper than heap-dumping.  
**Reference:** Chapter 19, pp. 200-211  

### 19.3 Reproduce leaks locally with siege

**Rule:** Simulate production load locally with siege against a list of suspected URLs, running at least 10,000 requests before drawing conclusions.  
**Why:** Leaks are small (40-300 bytes at a time); you need enough GC cycles to see growth above bloat noise.  
**Reference:** Chapter 19, pp. 200-211  
**Example:**

```ruby
siege -c 32 -f urls.txt -t 5M
```

### 19.4 Classify leaks with GC.stat and ObjectSpace

**Rule:** Log RSS, `GC.stat[:heap_live_slots]`, `GC.stat[:heap_free_slots]`, and `ObjectSpace.count_objects` while reproducing the leak to decide whether it is Ruby-object, C-extension, or VM-level.  
**Why:** Rising live slots point to a Ruby object leak; flat live/free slots with rising RSS usually mean a C-extension leak.  
**Reference:** Chapter 19, pp. 200-211  

### 19.5 Install a worker killer as a last-resort

**Rule:** If you genuinely cannot fix the leak (or need to delay the fix), deploy `puma_worker_killer`, `unicorn_worker_killer`, or Passenger Enterprise's memory cap to cycle processes before OOM.  
**Why:** Restarting before swap engages prevents OOM crashes and swap-induced slowdowns without needing to find the underlying bug first.  
**Reference:** Chapter 19, pp. 200-211  

## Chapter 20: Common ActiveRecord Pitfalls

### 20.1 Replace .all.each with find_each/in_batches

**Rule:** Replace any `Model.all.each` (or equivalent scope) with `find_each` or `in_batches` whenever the result set might contain many rows.  
**Why:** Loading every row instantiates every ActiveRecord object and their attributes at once, producing large one-shot allocations that Ruby will hold on to.  
**Reference:** Chapter 20, pp. 212-228  
**Example:**

```ruby
Rubygem.all.find_each do |g|
  g.name.upcase!
  g.save
end
```

### 20.2 Develop against production-like data

**Rule:** Keep a sanitized copy of production data (or a realistic seed) loaded locally so development reveals slow queries and N+1s.  
**Why:** Empty or trivial databases hide N+1s, missing indexes, and size-dependent code branches (`if some_count > 100 ...`).  
**Reference:** Chapter 20, pp. 212-228  

### 20.3 Spot N+1s in development logs

**Rule:** Watch development logs (with `config.active_record.verbose_query_logs = true`) for the characteristic repeating SQL shape of an N+1 query.  
**Why:** Verbose query logs print the exact line that triggered each query, making N+1s immediately traceable without the bullet gem.  
**Reference:** Chapter 20, pp. 212-228  
**Example:**

```ruby
# development.rb
config.active_record.verbose_query_logs = true
```

### 20.4 Keep ActiveRecord query methods out of instance methods

**Rule:** Do not use query methods like `where`, `find_by`, `order`, or `joins` inside model instance methods; use them only in controllers, helpers, and scopes.  
**Why:** When an instance method triggers a query and the caller iterates a collection, every iteration runs the query, producing an N+1.  
**Reference:** Chapter 20, pp. 212-228  

### 20.5 Replace query methods with Enumerable on loaded associations

**Rule:** When a model method only picks from an already-loaded association, rewrite it using `select`, `reject`, and `sort_by` instead of triggering new queries.  
**Why:** The win comes from instantiating fewer ActiveRecord objects, not from Ruby beating SQL; preloading plus Enumerable avoids the re-query.  
**Reference:** Chapter 20, pp. 212-228  
**Example:**

```ruby
def most_recent_version
  latest = versions.select(&:latest).sort_by(&:number)
  latest_for_cruby = latest.select { |v| v.platform == "ruby" }
  latest_for_cruby.last || latest.last || versions.last
end
```

### 20.6 Select only the columns you need

**Rule:** For slow queries on wide tables, use `select` (or `pluck`) to load only the columns the view needs.  
**Why:** Unused fat columns (text dumps, legacy imports) are instantiated on every record; skipping them saves memory and query time.  
**Reference:** Chapter 20, pp. 212-228  
**Example:**

```ruby
Rubygem.all.select(:name, :id)
# SELECT "rubygems"."name", "rubygems"."id" FROM "rubygems"
```

### 20.7 Use pluck when you only need raw values

**Rule:** When you only need an array of primitive values, prefer `pluck` over `select` + `map(&:attr)` so no ActiveRecord objects are instantiated.  
**Why:** pluck returns the raw SQL values; skipping the AR object layer saves memory and CPU.  
**Reference:** Chapter 20, pp. 212-228  
**Example:**

```ruby
Rubygem.all.pluck(:name)
```

### 20.8 Do not eager load more than a few associations

**Rule:** Avoid stacking `includes`/`eager_load` on more than a handful of associations, especially nested ones.  
**Why:** Eager-loading multiplies the number of instantiated ActiveRecord objects; a deep `includes` can be slower than the N+1 it replaces.  
**Reference:** Chapter 20, pp. 212-228  

### 20.9 Push aggregates into the database

**Rule:** Use ActiveRecord::Calculations (`average`, `sum`, `count`, `maximum`, `minimum`) to compute aggregates in the DB instead of loading rows and iterating in Ruby.  
**Why:** Calculation methods avoid instantiating ActiveRecord objects and run in a single SQL statement, which is both faster and lighter on memory.  
**Reference:** Chapter 20, pp. 212-228  
**Example:**

```ruby
Rubygem.average(:downloads).to_i
# SELECT AVG("rubygems"."downloads") FROM "rubygems"
```

### 20.10 Batch inserts/updates/deletes into single queries

**Rule:** Use `update_all`, `destroy_all`, or the `activerecord-import` gem for bulk changes; don't issue thousands of individual statements.  
**Why:** activerecord-import example: 100 publishers with 10K books and 3 reviews each goes from ~4M inserts to just 3, cutting an 18-hour job to under 2.  
**Reference:** Chapter 20, pp. 212-228  
**Example:**

```ruby
Rubygem.where("downloads > 100").in_batches do |relation|
  relation.update_all(popular_gem: true)
end
```

## Chapter 21: Backgrounding Work - Why Do Now What You Can Do Later?

### 21.1 Move slow or network-bound work off the request

**Rule:** Background any action that reliably takes longer than your average response time, that calls an external service, or that the user does not need completed synchronously.  
**Why:** Synchronous slow actions back up behind each other, raising p95 for the entire app even when the average is acceptable.  
**Reference:** Chapter 21, pp. 229-241  

### 21.2 Make every background job idempotent

**Rule:** Design each background job so running it twice with the same arguments produces the same result; guard side effects with database-level locks or flags.  
**Why:** Job processors only guarantee at-least-once delivery, so non-idempotent jobs send duplicate emails, double-charge, or corrupt data under retries.  
**Reference:** Chapter 21, pp. 229-241  
**Example:**

```ruby
around_perform do |job, block|
  user = job.arguments.first
  user.with_lock do
    return if user.signup_email_sent
    block.call && user.update_attributes(signup_email_sent: true)
  end
end
```

### 21.3 Scale workers by queue depth, not response time

**Rule:** Auto-scale background workers based on queue depth (and Little's Law), not on average job execution time.  
**Why:** Empty queues mean any extra workers are wasted capacity; deep queues are the signal that more workers actually help.  
**Reference:** Chapter 21, pp. 229-241  
**Example:**

```ruby
# Number of workers = average job execution time * jobs enqueued/sec
```

### 21.4 Split queues by average job duration

**Rule:** Put jobs of roughly equal duration in the same queue; keep long-running work (transcoding, reports) separate from fast jobs (email, webhooks).  
**Why:** Mixing slow and fast jobs lets long jobs block fast ones behind them, wasting worker capacity.  
**Reference:** Chapter 21, pp. 229-241  

### 21.5 Split large work into a map/reduce pipeline

**Rule:** Decompose large jobs (for example, a 100-customer report) into enqueue/compute/finalize stages that each do one unit of work.  
**Why:** Small, parallelizable jobs complete in (total work / workers) time instead of serializing on one worker.  
**Reference:** Chapter 21, pp. 229-241  

### 21.6 Set aggressive timeouts inside jobs

**Rule:** Configure aggressive network/library timeouts inside background jobs and rely on library-provided timeouts rather than `Timeout`.  
**Why:** Failing fast and retrying keeps workers available; Ruby's generic `Timeout` module is known to be unreliable.  
**Reference:** Chapter 21, pp. 229-241  

### 21.7 Don't bet on built-in uniqueness features

**Rule:** Do not depend on 'unique job' features from your queue to prevent duplicates; solve duplication through idempotency or throttling instead.  
**Why:** Even Sidekiq Enterprise's unique feature only holds for a limited time, so uniqueness-first designs fail under realistic conditions.  
**Reference:** Chapter 21, pp. 229-241  

### 21.8 Raise a red flag on repeated failures

**Rule:** Set explicit retry counts and wire every job into an exception-notifier that alerts after a job has failed a meaningful number of times.  
**Why:** Sidekiq's default of 25 retries often masks real problems; fewer retries catch permanently broken jobs earlier.  
**Reference:** Chapter 21, pp. 229-241  

### 21.9 Pick queue backend by reliability vs speed

**Rule:** Choose a SQL-backed queue (for example, Que) when you need ACID-level job reliability and a NoSQL-backed queue (Sidekiq on Redis) when you need raw throughput.  
**Why:** NoSQL queues are faster but cannot offer the same crash/duplication guarantees as ACID-compliant stores.  
**Reference:** Chapter 21, pp. 229-241  

### 21.10 Colocate the queue backend with the workers

**Rule:** Host the queue's datastore (Redis, Postgres) in the same datacenter/region as the worker servers that use it.  
**Why:** 50-80 ms of cross-region latency is added to every single Redis round-trip; for small jobs that dominates execution time.  
**Reference:** Chapter 21, pp. 229-241  

## Chapter 22: Caching in Rails

### 22.1 Cache anywhere your MART is violated

**Rule:** Use application-layer caching as the default strategy for hitting your server MART; only skip caching when the unoptimized code already meets the target.  
**Why:** Ruby runs less Ruby when you cache results; for most apps that is the only realistic path to 50-100 ms response times.  
**Reference:** Chapter 22, pp. 242-264  

### 22.2 Use key-based cache expiration over sweepers/observers

**Rule:** Build caches around keys that include the object's identity and `updated_at`, and never expire entries manually.  
**Why:** Changing data changes the cache key, so stale entries fall out via LRU eviction without manual invalidation and its bugs.  
**Reference:** Chapter 22, pp. 242-264  
**Example:**

```ruby
<% cache(todo) do %>
  ... a whole lot of work here ...
<% end %>
```

### 22.3 Use Russian Doll caching with a composite outer key

**Rule:** Nest fragment caches and construct the outer cache key from collection identities plus `maximum(:updated_at)` so the outer cache busts when inner members change.  
**Why:** A composite key invalidates only the outer cache when any child changes while still reusing unchanged inner fragments.  
**Reference:** Chapter 22, pp. 242-264  
**Example:**

```ruby
<% cache(["todo_list", @todos.map(&:id), @todos.maximum(:updated_at)]) do %>
  <% @todos.each do |todo| %>
    <% cache(todo) do %>
      <li class="todo"><%= todo.description %></li>
    <% end %>
  <% end %>
<% end %>
```

### 22.4 Wire touch:true on Russian Doll associations

**Rule:** Use `belongs_to :parent, touch: true` on parent-child associations when you rely on nested Russian Doll caches.  
**Why:** `touch: true` keeps the parent's `updated_at` in sync with child changes so the outer cache invalidates automatically.  
**Reference:** Chapter 22, pp. 242-264  

### 22.5 Pick the right cache backend for your topology

**Rule:** Use FileStore only on single-host, non-Heroku setups with large caches; MemoryStore only on small single-process deployments; and Redis/Memcache once you run more than 1-2 hosts.  
**Why:** FileStore is not LRU and is slow on Heroku's ephemeral disk; MemoryStore cannot be shared across processes; distributed stores add latency but share cache across hosts.  
**Reference:** Chapter 22, pp. 242-264  

### 22.6 Colocate the cache store with the app

**Rule:** Keep Redis/Memcache in the same datacenter as the application servers and benchmark the cache round-trip time.  
**Why:** Remote caches can take ~50 ms per fetch, which is slower than regenerating many fragments; don't cache anything cheaper than that threshold.  
**Reference:** Chapter 22, pp. 242-264  

### 22.7 Use an in-memory cache for hot, repeatedly-read values

**Rule:** Reach for an in-memory cache (such as LRURedux) for hot values that are cheap to store per process and read very frequently within a single request.  
**Why:** In-process caches are orders of magnitude faster than distributed caches; LRURedux benchmarked at ~337k ops/s vs ~6k ops/s for DalliStore.  
**Reference:** Chapter 22, pp. 242-264  

## Chapter 23: Making Rails Faster Than Sinatra

### 23.1 Require only the Rails components you use

**Rule:** Replace `require 'rails/all'` with explicit requires for the Rails railties/engines your app actually uses (e.g. drop ActionMailer, ActiveJob, or Sprockets on API servers).  
**Why:** Each unused railtie still loads several MB at boot; dropping Sprockets alone can save ~10 MB per process.  
**Reference:** Chapter 23, pp. 265-281  

### 23.2 Log to STDOUT, not to disk, in production

**Rule:** Configure `config.logger = Logger.new(STDOUT)` in production rather than writing logs to disk from the Rails process.  
**Why:** Disk logging is noticeably slower than STDOUT at high throughput; platforms like Heroku already expect STDOUT logs.  
**Reference:** Chapter 23, pp. 265-281  

### 23.3 Raise log level on extremely high-throughput apps

**Rule:** If logging cost matters at your throughput, raise `config.log_level` from `:info` to `:warn` (or higher) to drop the per-request log lines.  
**Why:** `:info` writes a couple of lines per request, which adds up under heavy load; `:warn` silences the noise without losing alerts.  
**Reference:** Chapter 23, pp. 265-281  
**Example:**

```ruby
config.log_level = :error
```

### 23.4 Use config.api_only for JSON-only APIs

**Rule:** Turn on `config.api_only = true` (or inherit from `ActionController::API`) for pure JSON apps.  
**Why:** API-only mode removes HTML-related middleware, cookies, and helpers, which together add measurable overhead per request.  
**Reference:** Chapter 23, pp. 265-281  

### 23.5 Delete middleware you don't use

**Rule:** Review `rake middleware` and remove default middleware you do not need (for example, `Rack::Sendfile` on Heroku, `ActionDispatch::Flash` in APIs) via `config.middleware.delete`.  
**Why:** About 30% of Rails overhead in a Hello World is spent traversing middleware; unused middleware is pure overhead.  
**Reference:** Chapter 23, pp. 265-281  
**Example:**

```ruby
config.middleware.delete ActionDispatch::Flash
config.middleware.delete Rack::Sendfile
```

## Chapter 24: Exceptions as Flow Control

### 24.1 Do not use exceptions for ordinary control flow

**Rule:** Treat exceptions as truly exceptional conditions; use `if/else`, explicit nil checks, or non-raising APIs for expected outcomes.  
**Why:** Raising and rescuing is 3.4x slower than a branch on MRI 2.5 and ~230x slower on JRuby 9.0 because of the stack-trace capture.  
**Reference:** Chapter 24, pp. 282-288  

### 24.2 Prefer find_by over find when missing is normal

**Rule:** Use `find_by` (which returns nil) instead of `find` (which raises) whenever the absence of a record is a normal case.  
**Why:** Code that rescues `ActiveRecord::RecordNotFound` on every request is paying the exception cost for an expected branch.  
**Reference:** Chapter 24, pp. 282-288  
**Example:**

```ruby
def user_loggedin?
  User.find_by(id: session[:user_id])
end
```

### 24.3 Audit the app with rack-mini-profiler trace-exceptions

**Rule:** Use rack-mini-profiler's trace-exceptions view to hunt for 2xx responses that silently raise and rescue exceptions and refactor them away.  
**Why:** Third-party libraries (Stripe, many HTTP clients) raise on ordinary outcomes; you need a tool to notice them.  
**Reference:** Chapter 24, pp. 282-288  

### 24.4 Use throw/catch instead of raise/rescue for stack unwinding

**Rule:** When you really do need to unwind the stack as control flow, prefer `throw`/`catch` with a symbol over `raise`/`rescue` with an exception class.  
**Why:** throw does not capture a backtrace, so it is close to the cost of an if/else in MRI and roughly 50x cheaper than exceptions on JRuby.  
**Reference:** Chapter 24, pp. 282-288  
**Example:**

```ruby
catch(:done) do
  loop do
    i += 1
    throw :done if i > 100_000
  end
end
```

### 24.5 Prefer HTTP libraries that don't raise on 4xx/5xx

**Rule:** For high-volume HTTP callers, use a library such as Typhoeus that does not raise on 4xx/5xx responses.  
**Why:** Web crawlers and API clients that catch exceptions on every non-2xx response pay a large per-request penalty.  
**Reference:** Chapter 24, pp. 282-288  

## Chapter 25: Webservers and I/O models

### 25.1 Use Puma, Unicorn-behind-NGINX, or Passenger

**Rule:** Deploy only application servers whose I/O model handles both slow clients and concurrent application work: Puma (clustered), Passenger 5+, or Unicorn behind NGINX.  
**Why:** Webrick and plain Unicorn are vulnerable to slow clients; only request-buffering + multi-process/thread servers can scale safely.  
**Reference:** Chapter 25, pp. 289-300  

### 25.2 Never run Unicorn without a reverse proxy

**Rule:** Do not run Unicorn in an environment where you cannot put a request-buffering reverse proxy (like NGINX) in front of it—Heroku is a prime example.  
**Why:** Unicorn workers are blocked while downloading a request, so slow clients can DoS them if no buffering proxy exists.  
**Reference:** Chapter 25, pp. 289-300  

### 25.3 Scale on queue time, not response time

**Rule:** Only add application instances when time spent in the request queue exceeds a noticeable threshold (roughly 5-10 ms).  
**Why:** Scaling cannot reduce execution time; it only reduces waiting time. An empty queue means new instances are wasted money.  
**Reference:** Chapter 25, pp. 289-300  

### 25.4 Scale worker hosts by job-queue depth

**Rule:** Treat background worker hosts exactly like web hosts: scale them on queue depth, not per-job execution time.  
**Why:** Empty queues mean new workers sit idle; queue depth is the only real signal of backlog.  
**Reference:** Chapter 25, pp. 289-300  

## Chapter 26: Memory Fragmentation

### 26.1 Tune MALLOC_ARENA_MAX on multithreaded Ruby

**Rule:** On multithreaded Ruby apps (Puma, Sidekiq) using glibc malloc, set `MALLOC_ARENA_MAX` to 2-4 and measure the memory/performance tradeoff.  
**Why:** glibc creates per-thread arenas that can double-to-quadruple RSS via fragmentation; MALLOC_ARENA_MAX=2 typically reclaims ~40% of RSS at ~13% throughput cost.  
**Reference:** Chapter 26, pp. 301-311  
**Example:**

```ruby
export MALLOC_ARENA_MAX=2
```

### 26.2 Prefer jemalloc for multithreaded Ruby servers

**Rule:** Compile Ruby with jemalloc (or LD_PRELOAD it) when running Puma or Sidekiq in production.  
**Why:** jemalloc's per-thread arena design fragments less than glibc and commonly delivers 2-3x memory savings on multithreaded Ruby workloads.  
**Reference:** Chapter 26, pp. 301-311  

### 26.3 Do not set MALLOC_ARENA_MAX=1

**Rule:** Avoid `MALLOC_ARENA_MAX=1`; pick 2 (or higher) instead.  
**Why:** A value of 1 gives only 1-2% extra memory savings over 2 but imposes a large throughput penalty from lock contention.  
**Reference:** Chapter 26, pp. 301-311  

## Chapter 27: Application Server Configuration

### 27.1 Run at least 3 child processes per server

**Rule:** Configure every Ruby web server/container to run at least 3 child processes (workers); prefer 8+ when resources allow.  
**Why:** Load balancers cannot reliably detect busy single-process hosts, so running 3+ processes insulates you from long requests hogging a server.  
**Reference:** Chapter 27, pp. 312-331  
**Example:**

```ruby
# Puma
workers Integer(ENV["WEB_CONCURRENCY"] || 3)
```

### 27.2 Size worker count by worst-case memory

**Rule:** Set child process count to roughly `TOTAL_RAM / (RAM_PER_PROCESS * 1.2)` using memory measured after 12-24 hours of production load.  
**Why:** Ruby processes grow after boot; sizing by startup memory leads to swap thrash once real traffic warms the process.  
**Reference:** Chapter 27, pp. 312-331  

### 27.3 Measure memory after at least 12 hours without restarts

**Rule:** Disable worker-killers/preboot and measure per-process RSS with `ps` (or Heroku Exec) only after 12-24 hours of live traffic.  
**Why:** Fresh processes start at 50-100% of their steady-state RSS, so sizing off a boot-time measurement undercounts.  
**Reference:** Chapter 27, pp. 312-331  

### 27.4 Cap process count by CPU hyperthreads

**Rule:** Target a process count of roughly 1.25-1.5x the number of available hyperthreads; memory-constrained apps can go up to 4x.  
**Why:** Exceeding CPU capacity leads to sustained high load average, measurable via Heroku log-runtime-metrics or equivalent.  
**Reference:** Chapter 27, pp. 312-331  

### 27.5 Use 5 threads per Puma worker on MRI

**Rule:** On MRI Ruby, set Puma threads to 5 per worker and leave it; do not set it higher without evidence.  
**Why:** Amdahl's Law: typical Ruby web apps are only 10-25% I/O-bound, so gains above ~5 threads are negligible on MRI.  
**Reference:** Chapter 27, pp. 312-331  
**Example:**

```ruby
threads 5, 5
```

### 27.6 Enable preload_app to benefit from copy-on-write

**Rule:** Turn on preloading (Puma `preload_app!`, Passenger, Unicorn `preload_app true`) so child processes share application memory with the parent.  
**Why:** Preloading lets the OS share read-only memory across workers; the savings are small but pure downside-free on forking servers.  
**Reference:** Chapter 27, pp. 312-331  

### 27.7 Target 70-80% memory and CPU utilization

**Rule:** Choose container sizes so average memory and CPU run at 70-80% of capacity once processes are stable.  
**Why:** Lower utilization wastes money; higher utilization gives no headroom for spikes and triggers swap or load-average alerts.  
**Reference:** Chapter 27, pp. 312-331  

### 27.8 Leave Ruby GC tuning alone on Ruby 2.3+

**Rule:** Do not tune `RUBY_GC_*` variables by default on Ruby 2.3+; only adjust them after measuring a specific limit being hit.  
**Why:** Most Ruby 2.3+ apps spend <1% of CPU in GC, and out-of-date tuning advice often makes things worse.  
**Reference:** Chapter 27, pp. 312-331  

## Chapter 28: All about CDNs

### 28.1 Put every production Ruby app behind a CDN

**Rule:** Serve every production Ruby web app through a CDN; pick the vendor based on point-of-presence coverage for your users and price.  
**Why:** CDNs cut SSL/TCP round-trip times, reduce load on your origin, and offload bandwidth at essentially no cost on modern tiers.  
**Reference:** Chapter 28, pp. 332-341  

### 28.2 Use the Rails app as the CDN origin

**Rule:** Set the CDN's origin to your Rails app rather than uploading static assets to S3 or similar intermediate stores.  
**Why:** Origin-pull keeps dev and prod aligned (12-factor parity) and avoids the complexity of a separate upload pipeline.  
**Reference:** Chapter 28, pp. 332-341  

### 28.3 Avoid 3rd-party script CDNs like CDNjs

**Rule:** Bundle libraries into your own application.js/css instead of pulling them from third-party CDNs like CDNjs or BootstrapCDN.  
**Why:** Separate files compress worse, introduce extra cross-origin connections, and the promised shared-cache benefit rarely materializes on real mobile caches.  
**Reference:** Chapter 28, pp. 332-341  

### 28.4 Set no-transform on responses you don't want modified

**Rule:** Send `Cache-Control: no-transform` for responses that must not be modified in transit (medical imaging, exact-byte binary formats).  
**Why:** Many CDNs recompress images or minify responses by default; no-transform is the only portable way to opt out.  
**Reference:** Chapter 28, pp. 332-341  

## Chapter 29: Interacting with (SQL) Databases

### 29.1 Always index foreign keys

**Rule:** Add a database index to every foreign key column, including polymorphic `*_type` + `*_id` pairs.  
**Why:** Foreign keys are queried constantly via associations; an unindexed FK turns routine reads into sequential scans.  
**Reference:** Chapter 29, pp. 342-352  
**Example:**

```ruby
add_index :comments, [:commentable_type, :commentable_id]
```

### 29.2 Prefer separate indexes until you need a multi-column index

**Rule:** Index each column individually first; add a multi-column index only when a specific query's EXPLAIN shows you need one.  
**Why:** Multi-column indexes are rigid (order and completeness matter), and Postgres can combine individual indexes via bitmap scans; add them only when justified.  
**Reference:** Chapter 29, pp. 342-352  

### 29.3 Index updated_at when using key-based caching

**Rule:** Add an index on `updated_at` (often descending) for any table you use in Russian Doll or key-based cache expiration schemes.  
**Why:** Key-based caches call `maximum(:updated_at)` on hot paths; without an index those calls scan the whole table.  
**Reference:** Chapter 29, pp. 342-352  
**Example:**

```ruby
add_index :product_groups, :updated_at, order: { updated_at: "DESC NULLS LAST" }
```

### 29.4 Use EXPLAIN ANALYZE to verify index use

**Rule:** Run `EXPLAIN ANALYZE` on your top 5 slowest queries from the performance monitor to confirm they use the expected indexes and sort methods.  
**Why:** EXPLAIN ANALYZE shows the real plan and timings; 99% of 'my index isn't being used' problems are visible in that output.  
**Reference:** Chapter 29, pp. 342-352  

### 29.5 Ensure Postgres is being vacuumed

**Rule:** Turn on autovacuum for any MVCC database (Postgres, SQLite) and run `VACUUM FULL` during maintenance windows.  
**Why:** Stale row versions bloat disk and throw off the query planner's statistics, which degrades future queries.  
**Reference:** Chapter 29, pp. 342-352  

### 29.6 Check thread math against datastore connection limits

**Rule:** Calculate total connections as `servers * processes * threads_per_process` (including preboot headroom) and compare to your database and Redis plan limits.  
**Why:** Scaling threads or dynos silently exhausts connection limits (Heroku Postgres standard 0 is 120 connections) and causes `ActiveRecord::ConnectionTimeoutError`.  
**Reference:** Chapter 29, pp. 342-352  

### 29.7 Consider disabling durability in test environments only

**Rule:** In local/CI test databases (never production), place the DB on a RAMdisk and turn off fsync/synchronous_commit to speed up write-heavy suites.  
**Why:** Test suites are expendable on crash; sacrificing ACID guarantees there can shave noticeable time off the run.  
**Reference:** Chapter 29, pp. 342-352  

## Chapter 30: Is JRuby For Me?

### 30.1 Consider JRuby for long-running, concurrent deployments

**Rule:** Evaluate JRuby for long-lived, highly concurrent apps (especially those that need true parallel threads); stay on CRuby for short-lived CLIs or apps with heavy C-extension dependencies.  
**Why:** After warmup, JRuby benchmarks ~1.3x CRuby and offers real parallel threads; the startup, memory, and C-extension tradeoffs only pay off for long-running workloads.  
**Reference:** Chapter 30, pp. 353-360  

### 30.2 Enable invokedynamic in JRuby production

**Rule:** Turn on `-Xcompile.invokedynamic=true` for JRuby production deployments once you have confirmed your code is stable.  
**Why:** invokedynamic gives dynamic-typed code a 2-4x speedup after warmup, which is most of JRuby's performance advantage.  
**Reference:** Chapter 30, pp. 353-360  

### 30.3 Use JRUBY_OPTS=--dev for development

**Rule:** Set `JRUBY_OPTS=--dev` in development to prioritize startup time over peak throughput.  
**Why:** The --dev flag switches off invokedynamic and the JIT for faster boot, without affecting production performance.  
**Reference:** Chapter 30, pp. 353-360  
**Example:**

```ruby
export JRUBY_OPTS="--dev"
```

### 30.4 Swap C-extension gems for JRuby-friendly equivalents

**Rule:** Gate C-extension gems under `platforms :ruby` and use Java-friendly alternatives (for example, `activerecord-jdbc-adapter`, `therhinoracer`) under `platforms :jruby`.  
**Why:** C extensions do not load on the JVM; forked servers (Unicorn, Puma clustered) also do not work on JRuby.  
**Reference:** Chapter 30, pp. 353-360  
**Example:**

```ruby
platforms :jruby do
  gem "activerecord-jdbc-adapter"
  gem "puma"
  gem "therhinoracer"
end
```

## Chapter 31: Alternative Memory Allocators

### 31.1 Try jemalloc before tuning anything else

**Rule:** Swap the default glibc malloc for jemalloc on production Ruby deployments by compiling with `--with-jemalloc` or using `LD_PRELOAD`.  
**Why:** jemalloc is a no-code-change, stable, multithreaded-friendly allocator that typically improves throughput and saves ~5-10% RSS, especially on Puma/Sidekiq workloads.  
**Reference:** Chapter 31, pp. 361-368  
**Example:**

```ruby
LD_PRELOAD=/usr/local/jemalloc/lib/libjemalloc.so ruby myscript.rb
```

### 31.2 Compile Ruby with --with-jemalloc on Ruby 2.3+

**Rule:** On Ruby 2.3+, build Ruby with `--with-jemalloc` so jemalloc is the default allocator for every process.  
**Why:** Rubies compiled with jemalloc get the allocator benefits without needing `LD_PRELOAD` on every invocation.  
**Reference:** Chapter 31, pp. 361-368  
**Example:**

```ruby
CONFIGURE_OPTS="--with-jemalloc" rbenv install 2.3.0
```

## Chapter 32: Making SSL Fast and Secure

### 32.1 Turn on SSL session resumption

**Rule:** Enable SSL session resumption (session cache and session tickets) in your web server/load balancer.  
**Why:** Session resumption removes a full network round-trip from every new TCP connection after the first, which is typically half of SSL's total negotiation time.  
**Reference:** Chapter 32, pp. 369-382  
**Example:**

```ruby
http {
  ssl_session_cache shared:SSL:10m;
  ssl_session_timeout 10m;
}
```

### 32.2 Enable OCSP stapling

**Rule:** Configure OCSP stapling on your web server so clients can verify certificate revocation without an extra round-trip to the CA.  
**Why:** Without stapling, browsers that do revocation checks make an extra network call; stapling costs nothing if unsupported by the client.  
**Reference:** Chapter 32, pp. 369-382  

### 32.3 Enable HSTS once your site is HTTPS-only

**Rule:** Turn on HTTP Strict Transport Security (HSTS) once your site fully supports HTTPS to skip HTTP-to-HTTPS redirects on return visits.  
**Why:** HSTS is primarily a security feature but also saves one redirect per cold visit; it has essentially no downsides for HTTPS-only sites.  
**Reference:** Chapter 32, pp. 369-382  

### 32.4 Pick cipher suites from Mozilla's recommendations

**Rule:** Choose cipher suites from Mozilla's SSL configuration generator, not from 'fast ciphers' lists.  
**Why:** Cipher choice is primarily a security decision, and Mozilla's recommended suites are already competitive on performance.  
**Reference:** Chapter 32, pp. 369-382  

### 32.5 Support forward secrecy (Diffie-Hellman) and ALPN

**Rule:** Enable ciphers that support forward secrecy (Diffie-Hellman key exchange) and compile against OpenSSL 1.0.2+ so ALPN works.  
**Why:** Forward secrecy and ALPN are prerequisites for SSL False Start in Chrome, Firefox, and Safari, which removes another round-trip.  
**Reference:** Chapter 32, pp. 369-382  

### 32.6 Provide the full intermediate certificate chain (no root)

**Rule:** Serve your server certificate along with every intermediate certificate, but omit the root CA.  
**Why:** Missing intermediates force the browser to fetch them (extra round-trips); sending the root is just wasted bytes because browsers already have it.  
**Reference:** Chapter 32, pp. 369-382  

### 32.7 Disable SSL compression

**Rule:** Leave SSL compression turned off on your server configuration.  
**Why:** SSL compression enables the CRIME session-hijacking attack and wastes CPU re-compressing already compressed assets.  
**Reference:** Chapter 32, pp. 369-382  

### 32.8 Validate SSL with the Qualys SSL test

**Rule:** Periodically run the Qualys Labs SSL test against your domain to verify session resumption, OCSP stapling, HSTS, DH exchange, and chain correctness.  
**Why:** Qualys reports every performance-relevant SSL setting in one place, so you catch regressions in SSL configuration changes.  
**Reference:** Chapter 32, pp. 369-382  

### 32.9 Do the connection math before adding pgbouncer

**Rule:** Before installing a connection pooler, compute `dynos * processes * threads` and verify that it actually exceeds your database plan's connection limit.  
**Why:** Connections are lazy; many apps think they need a pooler but never actually approach the limit in production.  
**Reference:** Chapter 32, pp. 369-382  

### 32.10 Configure pgbouncer default_pool_size per dyno

**Rule:** Set pgbouncer's `default_pool_size` to the maximum number of concurrent DB connections you expect from a single dyno (after subtracting preboot headroom), not to 1.  
**Why:** A pool size of 1 serializes all threads in the dyno through one DB connection and cripples throughput; sizing it correctly is the whole point of the pooler.  
**Reference:** Chapter 32, pp. 369-382  

## Chapter 33: The Easy Mode Stack

### 33.1 Default CDN: Cloudflare

**Rule:** Start new Ruby/Rails deployments on Cloudflare for CDN and SSL termination, and leave its optional 'add on' features (Railgun, Rocket Loader) off.  
**Why:** Cloudflare is free, has unlimited bandwidth, is simple to enable, and delivers HTTP/2 and SSL with minimal configuration.  
**Reference:** Chapter 33, pp. 383-388  

### 33.2 Default JS framework: Turbo or Turbolinks-style

**Rule:** Use Turbo (new apps) or jquery-pjax (legacy apps) as the default JavaScript framework for server-rendered Rails apps.  
**Why:** HTML-over-the-wire keeps DOM/CSSOM/VM state between navigations, giving SPA-like speed with far less JavaScript than React/Ember.  
**Reference:** Chapter 33, pp. 383-388  

### 33.3 Default web server: NGINX

**Rule:** Put NGINX in front of Ruby app servers; reach for openresty only when you need Lua scripting.  
**Why:** NGINX has emerged as the default, with lower memory and higher throughput than Apache.  
**Reference:** Chapter 33, pp. 383-388  

### 33.4 Default application server: Puma

**Rule:** Use Puma as the default Ruby application server; accept Passenger Enterprise or Unicorn-behind-NGINX only with their specific caveats.  
**Why:** Puma combines Unicorn-like multi-process with request-buffering and threading, and its I/O model fits typical Rails apps.  
**Reference:** Chapter 33, pp. 383-388  

### 33.5 Default host: Heroku

**Rule:** Default small-to-medium Ruby apps to Heroku (or similar PaaS) and only build custom devops when you have a real reason.  
**Why:** Heroku's constraints force horizontal scaling and memory discipline, and save more developer time than the extra infrastructure cost.  
**Reference:** Chapter 33, pp. 383-388  

### 33.6 Default web fonts: Google Fonts

**Rule:** Use Google Fonts to serve web fonts unless your designer specifically requires a font Google does not host.  
**Why:** Google Fonts provides per-UA optimizations, unicode-range subsetting, and WOFF2 serving for free.  
**Reference:** Chapter 33, pp. 383-388  

### 33.7 Default framework: Rails

**Rule:** Use Rails as the default Ruby web framework; switch away only for aesthetic, not performance, reasons.  
**Why:** On feature parity, Rails, Sinatra, and Hanami perform similarly; Rails' ecosystem advantage dwarfs the overhead.  
**Reference:** Chapter 33, pp. 383-388  

### 33.8 Default HTTP library: Typhoeus

**Rule:** Use Typhoeus for server-side HTTP calls unless you specifically need Faraday's pluggability.  
**Why:** Typhoeus is a libcurl wrapper, handles parallel requests, comes with a response cache, and does not raise exceptions on 4xx/5xx.  
**Reference:** Chapter 33, pp. 383-388  

### 33.9 Default database: Postgres on the same provider

**Rule:** Use Postgres, hosted by the same vendor as your application (Heroku Postgres on Heroku, RDS on EC2), and keep it up to date.  
**Why:** Minimizing DB latency per request is critical, and newer Postgres versions keep delivering meaningful performance upgrades (parallel queries, etc.).  
**Reference:** Chapter 33, pp. 383-388  

### 33.10 Default cache backend: Redis with LRU eviction

**Rule:** Use Redis as the Rails cache store and configure it for `allkeys-lru` (or similar LRU) eviction; use a separate Redis instance from background jobs.  
**Why:** Memcache offers no meaningful advantage; LRU eviction is required for key-based cache expiration to work correctly, and jobs need different eviction semantics.  
**Reference:** Chapter 33, pp. 383-388  

### 33.11 Default background job processor: Sidekiq

**Rule:** Use Sidekiq as the default background job processor; switch to a DB-backed queue like Que only when reliability/introspection trumps throughput.  
**Why:** Sidekiq consistently leads in throughput benchmarks; its latest releases have closed much of the reliability gap.  
**Reference:** Chapter 33, pp. 383-388  

### 33.12 Default performance monitor: New Relic (or Skylight)

**Rule:** Install New Relic (or Skylight/Scout/Datadog) on every production Ruby app from day one.  
**Why:** Even free tiers give the basic transactions/DB/browser views you need; there is no good reason to operate without one.  
**Reference:** Chapter 33, pp. 383-388  

### 33.13 Default performance testing: siege, ab, wrk

**Rule:** Run local load tests with siege, ab, or wrk; only add a SaaS like Blazemeter when you need CI-integrated performance tests.  
**Why:** These tools are free, reproducible, and scriptable; SaaS only makes sense when you need CI integration or geographic variety.  
**Reference:** Chapter 33, pp. 383-388  

### 33.14 Default real-time: polling via message_bus

**Rule:** Use the message_bus gem for real-time features; adopt ActionCable/WebSockets only when polling is demonstrably insufficient.  
**Why:** WebSockets are overkill for most apps and ActionCable is still hard to scale; polling handles 80% of use cases with less complexity.  
**Reference:** Chapter 33, pp. 383-388  

### 33.15 Default authentication: has_secure_password

**Rule:** Start with `has_secure_password` for authentication before reaching for Devise or similar gems.  
**Why:** Most Devise features are unused; has_secure_password covers the common bcrypt use case with no dependencies.  
**Reference:** Chapter 33, pp. 383-388  

### 33.16 Default memory allocator: jemalloc

**Rule:** Use jemalloc as the default memory allocator for Ruby servers.  
**Why:** All tested allocators were stable in production, and jemalloc usually delivers a small throughput and RSS win for free.  
**Reference:** Chapter 33, pp. 383-388  

### 33.17 Default view templating: ERB

**Rule:** Use ERB for view templates; fall back to Haml (via hamlit) only when you specifically need its syntax.  
**Why:** ERB renders 5-8x faster than HAML and 2-4x faster than Slim, with the fewest surprises.  
**Reference:** Chapter 33, pp. 383-388  

## Chapter 34: The Checklist

### 34.1 Stream large responses and landing pages

**Rule:** Use `render stream: true` (and `ActionController::Live` for very large payloads) on landing pages, complex controllers, and large CSV/JSON responses.  
**Why:** Streaming reduces time-to-first-byte and lets the browser start downloading `<head>` assets while Ruby is still building the body.  
**Reference:** Chapter 34, pp. 389-396  

### 34.2 Gzip static assets (and HTML when cheap)

**Rule:** Always gzip static assets, and gzip HTML responses too when you have a reverse proxy like NGINX that can do it at near-zero cost.  
**Why:** Gzip on assets is a pure win; for HTML it only pays off when a fast, async compressor (NGINX) handles it.  
**Reference:** Chapter 34, pp. 389-396  

### 34.3 Keep partials under control

**Rule:** Profile partial rendering with rack-mini-profiler and either cache partial output aggressively or inline hot partials as `.each` loops.  
**Why:** Partials have non-trivial per-render cost; iterating over hundreds of them is a common, invisible source of slow views.  
**Reference:** Chapter 34, pp. 389-396  
