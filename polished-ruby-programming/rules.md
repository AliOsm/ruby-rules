# Polished Ruby Programming Rules

Source-faithful extraction from *Polished Ruby Programming* by Jeremy Evans.

## Chapter 1: Getting the Most out of Core Classes

### 1.1 Start with core classes

**Rule:** Start with core classes, and add a custom class only when you see a clear advantage in doing so.  
**Why:** Core classes are more intuitive to Ruby programmers and usually perform better because they avoid extra indirection. A custom class should come later, when it clearly adds enough encapsulation or behavior to justify the overhead.  
**Reference:** Chapter 1, p. 4  

### 1.2 Use booleans when they fit

**Rule:** Use true and false whenever they will meet your needs.  
**Why:** true and false are the simplest Ruby values, so they should be used whenever they answer the question cleanly. That keeps the code easy to understand and avoids introducing more complex objects unnecessarily.  
**Reference:** Chapter 1, p. 5  

### 1.3 Return booleans from predicate methods

**Rule:** Methods ending in ? and equality or inequality operator methods should return true or false.  
**Why:** Predicate methods and equality-style methods are questions, so they should answer with a boolean. That matches how Ruby core methods behave and keeps their return values predictable.  
**Reference:** Chapter 1, p. 5  

### 1.4 Use nil for absence

**Rule:** Use nil when there is no information available or when something requested cannot be found.  
**Why:** nil is Ruby's standard marker for absence. Using it when information is missing or a lookup fails makes the API line up with the rest of Ruby.  
**Reference:** Chapter 1, p. 5  

### 1.5 Match failure to success type

**Rule:** If a method returns true on success, return false on failure; if it returns some other object on success, return nil on failure or raise an exception.  
**Why:** The failure value should match the success value's shape: boolean methods fail with false, and methods that return other objects on success usually fail with nil or raise. That gives callers a consistent way to handle success and failure.  
**Reference:** Chapter 1, pp. 5-6  

### 1.6 Do not memoize nil with ||=

**Rule:** Do not use ||= for memoization when the cached expression can return nil or false.  
**Why:** ||= only stops once the cached slot holds a truthy value. If the expression can legitimately return nil or false, Ruby will keep calling it instead of actually memoizing the result.  
**Reference:** Chapter 1, p. 7  
**Example:**

```ruby
@cached_value ||= some_expression # bad if some_expression can return nil or false

if defined?(@cached_value)
  @cached_value
else
  @cached_value = some_expression
end
```

### 1.7 Default to integers

**Rule:** Use integers unless you need to deal with fractional numbers.  
**Why:** Integers are the simplest numeric type and are the right default when you do not need fractions. Keeping numbers as integers avoids unnecessary complexity until fractional math is actually required.  
**Reference:** Chapter 1, p. 8  

### 1.8 Use rationals for exact fractional math

**Rule:** Use a rational when you need exact calculations with non-integer values; use floats when exactness is not important or you are only comparing numbers.  
**Why:** Rationals keep fractional math exact, while floats are faster but can accumulate rounding error. Use floats when exactness is not important or you are mainly comparing values.  
**Reference:** Chapter 1, pp. 10-11  
**Example:**

```ruby
f = 1.1
v = 0.0
1000.times { v += f }
v # => 1100.0000000000086

f = 1.1r
v = 0.0r
1000.times { v += f }
v # => (1100/1)
```

### 1.9 Reserve BigDecimal for fixed precision

**Rule:** Use BigDecimal only for fixed-precision domains such as database fixed-precision types or monetary calculations; otherwise prefer a rational or float.  
**Why:** BigDecimal is meant for fixed-precision domains such as money or database fixed-precision types. For most other fractional work, rationals or floats are simpler choices.  
**Reference:** Chapter 1, p. 12  

### 1.10 Use symbols for identifiers

**Rule:** Use symbols when you need an identifier and strings when you need text or data.  
**Why:** Symbols are Ruby's representation of identifiers such as method names, variables, and constants, so they are the natural fit when Ruby needs an internal ID. Strings are for text or bytes; using the wrong one usually means Ruby has to convert for convenience.  
**Reference:** Chapter 1, p. 15  
**Example:**

```ruby
foo.send(:add, bar)   # pass an identifier as a symbol
foo.send("add", bar)  # Ruby must convert the string at runtime
```

### 1.11 Do not default to automatic conversion

**Rule:** If you are not sure which trade-off is better, start by not automatically converting between strings and symbols.  
**Why:** Automatically converting between strings and symbols adds overhead and locks you into supporting both forms. If the trade-off is unclear, it is safer to avoid conversion first and add it later only if needed.  
**Reference:** Chapter 1, p. 15  

### 1.12 Prefer hashes over sets in hot paths

**Rule:** Use Set for non-performance-sensitive code when you want a nicer API, but prefer a hash directly for performance-sensitive code.  
**Why:** Set is convenient, but it is built on a hash and adds extra abstraction on top of it. In performance-sensitive code, using the hash directly avoids that extra overhead.  
**Reference:** Chapter 1, p. 20  
**Example:**

```ruby
album_artists = {}
album_infos.each do |_, _, artist|
  album_artists[artist] = true
end

artists.select { |artist| album_artists[artist] }
```

### 1.13 Use Struct for simple data classes

**Rule:** Use Struct for simple classes that are designed for storing data.  
**Why:** Struct is a lightweight way to define simple data-holding classes without writing a lot of boilerplate. It is a good fit when the object is mainly about storing data.  
**Reference:** Chapter 1, pp. 22-23  
**Example:**

```ruby
Artist = Struct.new(:name, :albums)

artist = Artist.new("Janelle Monae", ["Dirty Computer"])
artist.name
```

### 1.14 Freeze Structs for immutability

**Rule:** If you want immutable Struct instances, freeze the receiver in initialize.  
**Why:** Freezing in initialize makes Struct instances immutable right away. That protects them from later changes and makes their state easier to reason about.  
**Reference:** Chapter 1, p. 23  
**Note:** Applies to Struct subclasses.  
**Example:**

```ruby
A = Struct.new(:a, :b) do
  def initialize(...)
    super
    freeze
  end
end
```

## Chapter 2: Designing Useful Custom Classes

### 2.1 Ask whether a custom class is needed

**Rule:** Before creating a custom class, ask whether you really need to create it.  
**Why:** A custom class always adds conceptual overhead, so it should not be the first choice by default. If a core class already expresses the data well enough, it is often the simpler and more intuitive option.  
**Reference:** Chapter 2, p. 26  

### 2.2 Use a custom class for hiding and behavior

**Rule:** A custom class usually makes sense when you need both information hiding and custom behavior.  
**Why:** A custom class makes the most sense when it gives you both information hiding and behavior that the core classes do not provide together. That is when the added overhead starts paying for itself.  
**Reference:** Chapter 2, p. 28  
**Example:**

```ruby
class SymbolStack
  def initialize
    @stack = []
  end

  def push(sym)
    raise TypeError, "can only push symbols onto stack" unless sym.is_a?(Symbol)
    @stack.push([sym, clock_time])
  end

  def pop
    sym, pushed_at = @stack.pop
    [sym, clock_time - pushed_at]
  end

  private def clock_time
    Process.clock_gettime(Process::CLOCK_MONOTONIC)
  end
end
```

### 2.3 Delay one-off internal classes

**Rule:** If a custom class would be used only inside a single class and not accessed directly by users, consider not creating it yet.  
**Why:** If the class is only an internal detail for one other class, the extra type may not be worth the added complexity. Waiting lets you avoid creating a class before it has a real reuse case.  
**Reference:** Chapter 2, p. 28  

### 2.4 Treat SOLID as trade-offs

**Rule:** Do not apply SOLID principles dogmatically; judge whether each principle is a good trade-off for the application or library you are building.  
**Why:** SOLID principles can improve design, but they also add structure and can increase complexity. Treat them as trade-offs, not as rules to apply mechanically.  
**Reference:** Chapter 2, p. 29  

### 2.5 Delay complexity until needed

**Rule:** Delay increasing complexity in class design until you actually need the complexity.  
**Why:** It is easier to add complexity later than to remove it once callers depend on it. Starting simpler keeps the design easier to use until the extra flexibility is actually needed.  
**Reference:** Chapter 2, p. 31  

### 2.6 Preserve method shape in subclasses

**Rule:** When overriding a method in a subclass, try to ensure that it accepts the same argument types and returns the same argument type.  
**Why:** A subclass should preserve the argument and return shape of the methods it overrides so code written for the parent type still works. Changing that shape breaks substitutability.  
**Reference:** Chapter 2, p. 35  
**Example:**

```ruby
class MaxBy < Max
  def over?(n, by: 0)
    @max > n + by
  end
end
```

### 2.7 Use kind_of? when subclasses should work

**Rule:** When subclasses should be accepted, avoid instance_of? and exact class equality checks and use kind_of? instead.  
**Why:** instance_of? and class equality reject subclasses, which breaks the expectation that subclasses can stand in for their parents. kind_of? is the check that keeps subclasses acceptable.  
**Reference:** Chapter 2, p. 37  
**Example:**

```ruby
value.kind_of?(ExpectedClass) # accepts subclasses
value.instance_of?(ExpectedClass) # rejects subclasses
```

### 2.8 Split interfaces by useful categories

**Rule:** If you split a large interface into smaller interfaces, do it because you can clearly separate useful method categories, not just because the interface is large.  
**Why:** A large interface is only worth splitting when its methods naturally fall into useful categories that different users need. Size alone is not enough to justify the split.  
**Reference:** Chapter 2, p. 38  

### 2.9 Use dependency injection only for benefit

**Rule:** Use dependency injection only when you need it for a concrete benefit, such as testability or mocking.  
**Why:** Dependency injection can make code easier to test or swap out, but it also adds flexibility and maintenance cost. It is worth using only when that extra flexibility is actually beneficial.  
**Reference:** Chapter 2, p. 41  
**Example:**

```ruby
class CurrentDay
  def initialize(date: Date.today)
    @date = date
    @schedule = MonthlySchedule.new(date.year, date.month)
  end
end
```

### 2.10 Wait on custom data structures

**Rule:** Do not worry about custom data structures in Ruby until you have very large datasets that are a performance bottleneck.  
**Why:** Ruby arrays and hashes are already heavily optimized, so pure-Ruby custom data structures rarely beat them unless the data set is large enough to be a real bottleneck. If you do not already have that bottleneck, the simpler choice is usually better.  
**Reference:** Chapter 2, p. 47  

## Chapter 3: Proper Variable Usage

### 3.1 Prefer local variables

**Rule:** Use local variables as much as possible.  
**Why:** Local variables have the least indirection and are usually the fastest variable type in Ruby. That makes them the default choice whenever they can express the needed value.  
**Reference:** Chapter 3, p. 50  

### 3.2 Cache repeated work high in the scope

**Rule:** In code that can be called multiple times, cache method results in local variables at the highest possible safe level.  
**Why:** Anytime code can be called multiple times, caching method results in local variables will speed it up. If the result will be the same every time, moving that local to the highest safe level can provide a larger speedup.  
**Reference:** Chapter 3, p. 53  
**Example:**

```ruby
def to_proc
  start = self.start
  finish = self.finish

  if start && finish
    proc { |value| value >= start && value <= finish }
  elsif start
    proc { |value| value >= start }
  elsif finish
    proc { |value| value <= finish }
  else
    proc { true }
  end
end
```

### 3.3 Only localize constants in hot code

**Rule:** Only replace a constant reference with a local variable in very performance-sensitive code.  
**Why:** You can get a small speed boost by storing a constant reference in a local variable, but the gain is minimal. Outside code that is truly hot, the extra variable is not worth the conceptual overhead.  
**Reference:** Chapter 3, pp. 53-54  

### 3.4 Cache only stable expressions

**Rule:** Only cache an expression in a local variable when the expression is idempotent and will remain valid for the lifetime of the scope.  
**Why:** Caching is only safe when the expression is stable and has no side effects. If the value can change or the computation is not idempotent, hoisting it into a local variable can produce stale or wrong results.  
**Reference:** Chapter 3, pp. 55-57  
**Example:**

```ruby
# Unsafe in long-running code:
now = Time.now
greater_than_now = proc { |time| time > now }

# Safer when the value must stay current:
greater_than_now = proc { |time| time > Time.now }
```

### 3.5 Use snake_case ASCII local names

**Rule:** Name local variables with lower_snake_case using ASCII characters.  
**Why:** Readable local variable names should be easy to scan, and Ruby's convention is lower_snake_case. ASCII names are the safest default for code maintained by the widest set of Ruby programmers.  
**Reference:** Chapter 3, p. 61  

### 3.6 Scale local name length to scope

**Rule:** Make local variable names roughly inverse in length to the size of their scope, using more descriptive names for longer scopes.  
**Why:** Short scopes can use shorter names because the reader needs less context, but longer-lived values need names that are more descriptive. The goal is to keep code understandable without making it exhausting to read.  
**Reference:** Chapter 3, pp. 62-63  

### 3.7 Keep short block names narrow

**Rule:** Use single-letter or k and v style names only in short, simple blocks or where a library convention clearly establishes them.  
**Why:** Very short block names only work when the receiver and block context already make the yielded value obvious. If the block does more work or the context is less clear, the short name becomes too opaque.  
**Reference:** Chapter 3, pp. 64-65  

### 3.8 Use defined? for nilable ivar caches

**Rule:** When an instance-variable cache can legitimately be nil or false, use an explicit defined? check instead of ||=.  
**Why:** ||= cannot distinguish a missing cache entry from a cached nil, so it keeps recomputing nilable values. defined? lets you tell those cases apart.  
**Reference:** Chapter 3, p. 67  
**Example:**

```ruby
def value
  return @value if defined?(@value)
  @value = may_return_nil
end
```

### 3.9 Freeze data for reliable object caching

**Rule:** For reliable caching inside objects, work with frozen objects that contain an unfrozen cache, and do not mutate arguments you do not control.  
**Why:** If cached data depends on mutable objects, later mutations can make the cache inaccurate. Freezing the data gives the cache a stable basis and makes the result more reliable.  
**Reference:** Chapter 3, p. 70  
**Example:**

```ruby
def initialize(line_items, tax_rate)
  @line_items = line_items.map { |item| item.dup.freeze }.freeze
  @tax_rate = tax_rate
  @cache = {}
  freeze
end
```

### 3.10 Copy ivars to locals before foreign blocks

**Rule:** Before a block may run under a different self, copy needed instance variables into local variables and use the locals inside the block.  
**Why:** Copying instance variables into locals before yielding to a foreign block avoids repeated lookups and gives the block a stable snapshot of the values. It is a common way to make hot code faster and less exposed to outside mutation.  
**Reference:** Chapter 3, p. 73  
**Example:**

```ruby
def line_item_taxes
  tax_rate = @tax_rate

  @line_items.map do |item|
    tax_rate * item.price * item.quantity
  end
end
```

### 3.11 Avoid tiny instance variable names

**Rule:** Name instance variables with @lower_snake_case and avoid single-letter or other very short names.  
**Why:** Instance variables are part of an object's internal state, so they need names that communicate their role clearly. Tiny names make that state harder to understand later.  
**Reference:** Chapter 3, p. 73  

### 3.12 Do not change constants casually

**Rule:** Do not modify constants unless you have to, especially constants from external code such as libraries.  
**Why:** Constants are part of a library's public surface unless you deliberately hide them, so changing them casually can break callers. Treat constant changes with the same compatibility care as public methods.  
**Reference:** Chapter 3, p. 75  

### 3.13 Never use class variables

**Rule:** Never use class variables.  
**Why:** Class variables have confusing inheritance behavior and the Ruby core team no longer considers them worth fixing. Because of that, the safest rule is not to use them at all.  
**Reference:** Chapter 3, p. 81  
**Example:**

```ruby
class A
  @@a = 1

  def value
    @@a
  end
end

class B < A
  @@a = 2
end

A.new.value # => 2
```

### 3.14 Do not smuggle data through globals

**Rule:** Do not use global variables or similar shortcuts to pass high-level data into low-level code; pass the data as method arguments instead.  
**Why:** User-defined globals create shared state that is hard to track and easy to conflict with. They should be avoided unless you truly need the performance or environment-level behavior that only a global gives you.  
**Reference:** Chapter 3, pp. 90-91  

## Chapter 4: Methods and Their Arguments

### 4.1 Prefer explicit singleton method definitions

**Rule:** When defining methods on a class object, prefer the explicit self.method form and avoid instance_eval when you do not need it.  
**Why:** def self.method is the clearest default way to define what Ruby programmers call a class method. The other forms are real, but they are more specialized and easier to overuse.  
**Reference:** Chapter 4, p. 96  
**Example:**

```ruby
class Foo
  def self.bar
    :baz
  end
end
```

### 4.2 Scale method names to call frequency

**Rule:** Make method names shorter when the method will be called more often, and longer and more descriptive when it will be called rarely.  
**Why:** Methods that are called often should have short names because the cost of writing and reading them is paid repeatedly. Rarely called methods can afford longer, more descriptive names.  
**Reference:** Chapter 4, pp. 98-99  

### 4.3 Treat special method names carefully

**Rule:** Give extra consideration before defining to_proc, call, ===, or [], because each commits the object to a core calling or matching role.  
**Why:** Methods like to_proc, call, ===, and [] define how an object participates in core Ruby syntax, so adding them is a strong commitment. Be sure about the object's role before choosing those names.  
**Reference:** Chapter 4, pp. 99-100  

### 4.4 Prefer no-argument methods when possible

**Rule:** If a method can work without arguments, prefer that design.  
**Why:** A zero-argument method is simpler for both callers and the Ruby VM, so it is the best default when the API does not truly need an argument. Arguments should be added only when they materially improve the method.  
**Reference:** Chapter 4, pp. 100-101  

### 4.5 Think hard about positional ordering

**Rule:** Before writing a method with many required positional arguments, think carefully about argument-ordering problems.  
**Why:** With more than one positional argument, the order becomes part of the API and can be hard for callers to remember. That makes positional ordering a design choice you need to think through carefully.  
**Reference:** Chapter 4, p. 104  
**Example:**

```ruby
screen.draw_box(0, 0, 10, 20)
# Ambiguous: x1, y1, x2, y2 or x1, x2, y1, y2?
```

### 4.6 Do not add classes just for argument order

**Rule:** Do not create a separate class just to avoid method argument ordering issues; only create it when it makes sense in the domain model.  
**Why:** Creating a separate class only to avoid positional ordering adds allocation and cognitive overhead. It is worth doing only when that class is already a meaningful part of the domain model.  
**Reference:** Chapter 4, p. 104  

### 4.7 Avoid optional arguments before required ones

**Rule:** Avoid adding optional positional arguments before required positional arguments.  
**Why:** Optional arguments before required ones are awkward to call and unusual in Ruby APIs. They are best avoided unless compatibility forces you to keep that shape.  
**Reference:** Chapter 4, p. 108  

### 4.8 Consider arrays instead of rest arguments

**Rule:** When considering a rest argument, always consider whether accepting a single array argument would be better.  
**Why:** Rest arguments are flexible, but they are not always the nicest interface. If callers usually already have an array, a single array argument can be clearer and avoid extra splatting.  
**Reference:** Chapter 4, p. 109  
**Example:**

```ruby
EMPTY_ARRAY = [].freeze

def values(items = EMPTY_ARRAY)
  items = items.dup
  items << :default
end
```

### 4.9 Prefer keyword arguments for new option APIs

**Rule:** For new code, prefer keyword arguments to an optional positional hash argument.  
**Why:** For new methods, keyword arguments have nice properties: explicit keyword calls do not allocate a hash, and unrecognized keywords raise an immediate ArgumentError. That avoids the ignored-keyword behavior of an optional positional hash argument.  
**Reference:** Chapter 4, p. 118  
**Note:** For new methods.  
**Example:**

```ruby
def draw_box(x1:, y1:, x2:, y2:)
end

screen.draw_box(x1: 0, x2: 10, y1: 0, y2: 20)
```

### 4.10 Use **nil when reserving future keywords

**Rule:** For a new method that does not yet accept keywords, use **nil if you may want to add keywords later.  
**Why:** Without **nil, callers can pass keyword syntax and Ruby may treat it as a positional hash for backward compatibility. If you later add real keywords, those callers break; **nil makes Ruby reject that usage up front so adding keywords later is safer.  
**Reference:** Chapter 4, pp. 118-119  
**Note:** For new methods.  
**Example:**

```ruby
def foo(bar)
  bar
end

foo(bar: 1) # => {:bar=>1}
# Adding real keywords later breaks this caller.


def foo(bar, **nil)
  bar
end

foo(bar: 1) # raises ArgumentError immediately
```

### 4.11 Prefer optional keywords when extending APIs

**Rule:** When adding an optional argument to an existing method, prefer an optional keyword argument unless you have a good reason not to.  
**Why:** Optional keywords are usually easier to extend than optional positional arguments because later additions do not force callers to fill in extra nil values. That makes them a better default when evolving an API.  
**Reference:** Chapter 4, p. 123  

### 4.12 Do not silently change yielded arity

**Rule:** Do not silently change the arity of what a method yields to a block; trigger new block behavior explicitly, preferably with a keyword argument.  
**Why:** Changing the number of yielded arguments can silently work for some blocks but break lambdas because lambdas are strict about arity. Once a block contract is public, it should not change casually.  
**Reference:** Chapter 4, pp. 124-125  
**Example:**

```ruby
def foo(bar, include_initial: false)
  if include_initial
    yield(bar, @baz, @initial || 0)
  else
    yield(bar, @baz)
  end
end
```

### 4.13 Decide block behavior before adding block support

**Rule:** Think long and hard about how a method should use a block before adding block support.  
**Why:** Block behavior is hard to change compatibly because a method gets only one block slot, and callers often rely on that behavior. Decide the block contract carefully up front, because later changes are expensive.  
**Reference:** Chapter 4, pp. 127-128  

### 4.14 Default methods to private

**Rule:** Only make a method public if users must call it; if you are not sure, make it private.  
**Why:** Private methods are implementation details, so they should be the default unless you are intentionally committing to public API support. Keeping the public surface small makes long-term maintenance easier.  
**Reference:** Chapter 4, p. 130  

### 4.15 Avoid protected except for one narrow case

**Rule:** Avoid protected visibility except when another method in the same class needs to call the method and you want to avoid the overhead of send.  
**Why:** Protected visibility is mainly useful for internal library calls where you want to avoid send. Outside that narrow case, it adds backward-compatibility complexity without much benefit.  
**Reference:** Chapter 4, pp. 130-131  

### 4.16 Hide internal constants

**Rule:** Use private_constant for any constant you do not want to expose to users.  
**Why:** Private constants should be hidden unless you have a clear reason to expose them. Public constants are API, so hiding internal ones makes future changes safer.  
**Reference:** Chapter 4, p. 131  
**Example:**

```ruby
InternalParser = Class.new
private_constant :InternalParser
```

### 4.17 Deprecate when renaming public methods

**Rule:** When renaming a public method, keep the old method as a delegator that issues a deprecation warning.  
**Why:** Renaming a public method breaks callers, so the safe path is to keep the old entry point temporarily, warn, and forward to the new one. That lets users migrate without a sudden break.  
**Reference:** Chapter 4, p. 134  

### 4.18 Use ruby2_keywords for Ruby 2 and 3 delegation

**Rule:** If delegated code must run correctly on both Ruby 2 and Ruby 3, use old-style *args delegation and mark the method with ruby2_keywords.  
**Why:** ruby2_keywords is the compatibility bridge for delegation code that must work on both Ruby 2 and Ruby 3. It preserves keyword passing through *args delegation when you cannot yet switch everything to explicit keyword forwarding.  
**Reference:** Chapter 4, p. 135  
**Example:**

```ruby
def wrapper(*args, &block)
  target(*args, &block)
end
ruby2_keywords(:wrapper) if respond_to?(:ruby2_keywords, true)
```

## Chapter 5: Handling Errors

### 5.1 Use return values when absence is expected

**Rule:** For []-style data access, do not raise if the call could succeed when the receiver contains different data.  
**Why:** Ruby's [] convention is to return nil when the same access could succeed later if the receiver contained different data, such as a larger array or a hash with an added key. Raise only when the access can never work for that receiver shape, as with asking a Struct for a member it does not define.  
**Reference:** Chapter 5, pp. 141-143  
**Example:**

```ruby
ary = [1, 2, 3]
ary[3] # => nil
ary << 4
ary[3] # => 4

A = Struct.new(:a)
a = A.new(1)
a[:b] # raises NameError
```

### 5.2 Do not hide ignored failure behind return values

**Rule:** Be especially wary of using return values to indicate errors when the caller does not need to use the return value.  
**Why:** When a method's return value is usually ignored, a return-value-based failure can linger unnoticed for a long time. Raising an exception makes the failure visible instead of silently letting the caller proceed.  
**Reference:** Chapter 5, p. 145  

### 5.3 Raise for unexpected or uncommon errors

**Rule:** In almost all cases, unexpected or uncommon errors should be raised as exceptions instead of being handled with return values.  
**Why:** Unexpected or uncommon failures should not be easy to ignore. If you signal them with return values, callers can miss the failure and continue silently; raising an exception makes the problem visible immediately.  
**Reference:** Chapter 5, p. 145  

### 5.4 Design APIs to resist misuse

**Rule:** When designing an API, make it not only easy to use but also difficult to misuse.  
**Why:** Callers make mistakes, especially around security-sensitive behavior. If misuse is hard to write or obvious when it happens, the API reduces hidden failure modes instead of relying on every caller to remember the right pattern.  
**Reference:** Chapter 5, p. 147  

### 5.5 Use separate raising and boolean methods

**Rule:** When callers need both raising behavior and true-or-false behavior, provide separate methods instead of one ambiguous method.  
**Why:** If callers need both exception-raising behavior and true-or-false behavior, keep those behaviors in separate methods. A ? suffix signals a boolean method, while the non-? form can raise and be rescued centrally.  
**Reference:** Chapter 5, p. 148  
**Example:**

```ruby
class Authorizer
  def self.check(user, action)
    raise InvalidAuthorization unless allowed?(user, action)
  end

  def self.allowed?(user, action)
    new(user, action).authorized?
  end
end
```

### 5.6 Avoid backtraceless exceptions by default

**Rule:** Avoid backtraceless exceptions by default in libraries.  
**Why:** Backtraceless exceptions may be faster, but they remove debugging information that users will often need. That makes them a poor default for libraries.  
**Reference:** Chapter 5, p. 151  

### 5.7 Make backtraceless exceptions opt-in

**Rule:** If you support backtraceless exceptions for performance, limit them to specific exception types and enable them only through an option or setting.  
**Why:** If you offer backtraceless exceptions for performance, keep them limited to specific exception types and enable them only through an option or setting. That preserves the optimization without making debugging harder for everyone.  
**Reference:** Chapter 5, p. 151  

### 5.8 Retry only specific transient errors

**Rule:** When retrying, limit retries to specific exception classes that represent transient failures.  
**Why:** Retry only exception classes that actually represent transient failures. Retrying unrelated exceptions can hide bugs or loop forever.  
**Reference:** Chapter 5, p. 153  
**Example:**

```ruby
uri = URI("http://example.local/file")

begin
  Net::HTTP.get_response(uri)
rescue SocketError, SystemCallError, Net::HTTPBadResponse
  retry
end
```

### 5.9 Do not retry forever

**Rule:** Do not retry an infinite number of times; choose a reasonable limit instead.  
**Why:** Infinite retries are usually a bad idea because the failure may never clear. A reasonable retry limit lets the code recover without hanging forever.  
**Reference:** Chapter 5, p. 156  
**Example:**

```ruby
retries = 0

begin
  Net::HTTP.get_response(uri)
rescue SocketError, SystemCallError, Net::HTTPBadResponse
  retries += 1
  raise if retries > 3
  retry
end
```

### 5.10 Wait between retries

**Rule:** Do not retry immediately in real-world situations; wait between retry attempts.  
**Why:** Immediate retries are unlikely to help in real-world failures. Waiting between attempts gives external services time to recover and avoids hammering them repeatedly.  
**Reference:** Chapter 5, p. 157  
**Example:**

```ruby
retries = 0

begin
  Net::HTTP.get_response(uri)
rescue SocketError, SystemCallError, Net::HTTPBadResponse
  retries += 1
  raise if retries > 3
  sleep(3)
  retry
end
```

### 5.11 Use exponential backoff with jitter

**Rule:** For repeated retries, increase the wait time between attempts and add randomness to avoid a thundering herd.  
**Why:** Exponential backoff makes repeated retries less aggressive as failures continue, which better matches the likelihood of recovery. Adding jitter avoids a thundering herd of processes retrying at the same time.  
**Reference:** Chapter 5, pp. 157-158  
**Example:**

```ruby
retries = 0

begin
  Net::HTTP.get_response(uri)
rescue SocketError, SystemCallError, Net::HTTPBadResponse
  retries += 1
  raise if retries > 3
  sleep(3 * (0.5 + rand / 2) * 1.5**(retries - 1))
  retry
end
```

### 5.12 Use a circuit breaker gem in production

**Rule:** For production circuit breakers, prefer one of the existing Ruby circuit breaker gems instead of writing your own implementation.  
**Why:** Production circuit breakers are more complex than a simple retry guard. Use an existing Ruby gem instead of writing your own production implementation.  
**Reference:** Chapter 5, p. 161  

### 5.13 Raise library-specific exceptions

**Rule:** Raise an exception class related to your library instead of a generic RuntimeError.  
**Why:** A library-specific exception class lets callers rescue your library's failures separately from unrelated errors. Raising RuntimeError gives them no such distinction.  
**Reference:** Chapter 5, p. 162  
**Example:**

```ruby
module Foo
  class Error < StandardError
  end

  def foo(bar)
    raise Error, "bad bar: #{bar.inspect}" unless allowed?(bar)
  end
end
```

### 5.14 Subclass StandardError, not Exception

**Rule:** Subclass StandardError for library errors and subclass Exception only in very rare cases.  
**Why:** StandardError is the normal base class for application and library errors, and bare rescue catches it. Subclasses of Exception usually bypass ordinary rescue clauses and should be rare.  
**Reference:** Chapter 5, p. 162  

### 5.15 Keep exception hierarchies simple

**Rule:** Keep your exception class hierarchy as simple as possible, adding separate exception classes only when users are likely to handle them differently.  
**Why:** Start with one general library error class and add subclasses only when users need to handle a particular failure differently. That avoids exception-class proliferation and keeps the hierarchy easy to understand.  
**Reference:** Chapter 5, pp. 162-163  

### 5.16 Avoid defensive type checks

**Rule:** Except in special cases, avoid defensive programming based on object types and just use the object directly.  
**Why:** In Ruby, it is usually better to rely on what an object responds to than to guard on its concrete class. Defensive type checks are unidiomatic except in special cases where the underlying type really matters.  
**Reference:** Chapter 5, p. 165  

## Chapter 6: Formatting Code for Easy Reading

### 6.1 Write naturally when you maintain alone

**Rule:** If you are the sole maintainer of the code, write in the way that feels most natural to you.  
**Why:** If only one programmer maintains the code, syntactic consistency matters less than writing in the style that is most natural to that programmer. The main goal is productivity for the person who has to read and change it.  
**Reference:** Chapter 6, p. 170  

### 6.2 Enforce syntactic consistency

**Rule:** If a significant portion of the team leans toward syntactic consistency, enforce syntactic consistency.  
**Why:** If enough of the team cares about consistency, enforcing it can improve productivity by reducing review friction. It helps the philosophers on the team, and usually does not significantly hurt the poets.  
**Reference:** Chapter 6, p. 171  

### 6.3 Do not enforce consistency without evidence

**Rule:** If your code reviews do not show many syntax-style complaints, there is probably little advantage in enforcing syntactic consistency.  
**Why:** If code reviews are not producing many syntax-style complaints, the benefit of enforcing consistency is probably low. In that case, stricter rules mostly add friction and reduce enjoyment.  
**Reference:** Chapter 6, pp. 171-172  

### 6.4 Start RuboCop from disabled-by-default

**Rule:** If you use RuboCop to enforce syntactic consistency, start with AllCops:DisabledByDefault and enable only the cops your team finds useful.  
**Why:** RuboCop's default set includes many cops that may not be useful for a given library. Starting with DisabledByDefault keeps enforcement focused on the rules your team actually wants.  
**Reference:** Chapter 6, p. 172  
**Example:**

```yaml
AllCops:
  DisabledByDefault: true
```

### 6.5 Do not enforce arbitrary metric limits

**Rule:** Do not enforce arbitrary class, module, method, block, nesting, or parameter limits.  
**Why:** Arbitrary limits on class size, method length, nesting, or parameter count do not make code better. If a better approach existed within the limit, it probably would already have been used.  
**Reference:** Chapter 6, p. 173  

### 6.6 Do not refactor just to satisfy limits

**Rule:** Do not split or rearrange code just to satisfy arbitrary limits; refactor only when the new structure makes sense on its own merits.  
**Why:** Splitting code solely to satisfy a metric limit is just rearranging the deck chairs. Refactor only when the new structure makes sense on its own merits.  
**Reference:** Chapter 6, pp. 173-176  

### 6.7 Use ruby -wc for objective checks

**Rule:** Use ruby -wc to check for objective syntax and semantic problems.  
**Why:** ruby -wc checks syntax and other objective problems without trying to impose subjective style rules. That makes it a better fit for verifying code than arbitrary formatting cops.  
**Reference:** Chapter 6, p. 178  
**Example:**

```sh
ruby -wc --disable-gems lib/example.rb
```

### 6.8 Prioritize understandability over formatting

**Rule:** Focus on the understandability of your code, not the formatting of your code.  
**Why:** Formatting matters only insofar as it helps humans understand the code. If a formatting rule hurts clarity, understandability should win.  
**Reference:** Chapter 6, p. 179  

## Chapter 7: Designing Your Library

### 7.1 Prioritize user experience

**Rule:** Understand how the user will use the library and simplify that usage as much as possible.  
**Why:** Design the library around how users will actually discover and use it, and simplify that path as much as possible. The user's first impression and first successful usage matter a lot.  
**Reference:** Chapter 7, p. 184  

### 7.2 Choose an easy, unique name

**Rule:** Choose a library name that is short, easy to pronounce and spell, and not already used by another Ruby library or other remotely popular technology.  
**Why:** A short, easy-to-spell name helps people find and remember the library. Uniqueness matters because taken names, legal conflicts, and common-word search noise can all make the library harder to use.  
**Reference:** Chapter 7, pp. 184-185  

### 7.3 Check RubyGems first

**Rule:** Before deciding on a library name, check RubyGems to make sure the gem name you want is available.  
**Why:** If the gem name is already taken, you may have to rename before you can publish. Checking RubyGems up front avoids that surprise and tells you whether the name is actually available.  
**Reference:** Chapter 7, p. 184  

### 7.4 Do not announce before release

**Rule:** Do not announce a library until it is available in gem form for people to use easily.  
**Why:** Announcing before the gem is available is premature, because users need something they can install and use. If there is a naming conflict, rename first and announce after the gem exists.  
**Reference:** Chapter 7, p. 184  

### 7.5 Follow extension gem naming

**Rule:** If the library is closely related to another library or is an extension for it, follow the library_name-extension_name gem naming convention.  
**Why:** The library_name-extension_name convention makes it clearer that the gem extends another library. It is the recommended naming pattern, even though other forms exist.  
**Reference:** Chapter 7, p. 186  

### 7.6 Lead with usage examples

**Rule:** Put usage examples near the top of the website or repository home page, and make sure the README includes basic usage examples early.  
**Why:** Users want concrete examples near the top, not abstract class or method docs. Putting usage examples early in the website or README helps them understand quickly whether the library is what they need.  
**Reference:** Chapter 7, p. 186  

### 7.7 Design the simplest interface

**Rule:** Think of what the library should do, and then what the simplest interface for it would be.  
**Why:** Start from the user's task and look for the simplest interface that accomplishes it. The best interface is usually the one with the least ceremony that still remains clear.  
**Reference:** Chapter 7, pp. 186-188  
**Example:**

```ruby
ToCSV.csv([[1, 2], [3, 4]])
ToCSV.([[1, 2], [3, 4]])
ToCSV[[[1, 2], [3, 4]]]
```

### 7.8 Do not require implementation details upfront

**Rule:** When designing an interface, you do not need to know how to implement it upfront, but you should know it is possible to implement.  
**Why:** You do not need the implementation fully worked out before designing the interface, and knowing too much can push you toward a worse interface. You still need enough confidence that the interface is actually implementable.  
**Reference:** Chapter 7, p. 187  

### 7.9 Estimate library size early

**Rule:** Have an idea upfront of how large the library could be, even if you expect the initial release to be fairly small.  
**Why:** A library's likely size affects how you should design it, even if the first release is small. A small single-purpose library and a larger extensible framework need very different design choices.  
**Reference:** Chapter 7, p. 189  

### 7.10 Split out a new general library when needed

**Rule:** If expanding a small single-purpose library would add significant internal complexity, consider designing a new more general library and have the older library use it internally.  
**Why:** If adding new capabilities would make a small library internally awkward and complex, it can be better to create a more general library and have the old one use it internally. That preserves the simple API without forcing a tangled expansion.  
**Reference:** Chapter 7, p. 190  

### 7.11 Combine cases fully covered by an option

**Rule:** When one method's behavior is completely handled by another case, combine them into a method with an optional argument instead of maintaining separate implementations.  
**Why:** If one use case is completely covered by another case with a default option value, combine them into one implementation. That reduces duplicate code and keeps the behavior aligned.  
**Reference:** Chapter 7, pp. 197-198  
**Example:**

```ruby
def first_record(offset: 0)
  reset
  offset.times { next_record }
  next_record
end

def record_at_offset(offset)
  first_record(offset: offset)
end
```

### 7.12 Keep simple wrappers for awkward general APIs

**Rule:** If a single general internal method produces an awkward public interface, add aliases or wrapper methods for the interface users should call.  
**Why:** A general internal API can be useful, but if it is awkward for users, keep a simpler wrapper or alias around it. The wrapper preserves the easy public interface while still reusing the general implementation.  
**Reference:** Chapter 7, pp. 199-200  
**Example:**

```ruby
def first_record(offset: 0, &block)
  _first_n_records(offset: offset, &block)
end

def first_n_records(number, offset: 0, &block)
  _first_n_records(number: number, offset: offset, &block)
end
```

### 7.13 Raise manually when refactoring removes block errors

**Rule:** If refactoring turns a method that used to require a block into one where blocks are optional, raise an error manually if the original API should still require a block.  
**Why:** A refactor that routes multiple methods through one implementation can accidentally make a formerly block-required method accept calls without a block, because Ruby block arguments are optional by default. If the old API should still require a block, raise manually so the refactor does not silently change behavior.  
**Reference:** Chapter 7, pp. 201-202  
**Example:**

```ruby
def first_n_matching_records_starting_at_offset(n, o, &blk)
  raise ArgumentError, "block required" unless blk
  _first_n_records(number: n, offset: o, &blk)
end
```

## Chapter 8: Designing for Extensibility

### 8.1 Use modules for repeated per-object behavior

**Rule:** If you are defining the same method behavior on multiple objects, use modules instead of manually defining singleton methods on each object.  
**Why:** When you need the same method behavior on multiple objects, modules are the idiomatic way to share it. Manually defining singleton methods on each object works, but it is a code smell when repeated.  
**Reference:** Chapter 8, p. 206  

### 8.2 Constrain extensibility deliberately

**Rule:** Design the plugin system so the library is extensible in the parts that should be extensible, and not in parts that do not need to be extensible.  
**Why:** A plugin system should expose only the extension points that make sense. The point is to keep extensibility where it belongs and avoid making the whole library mutable.  
**Reference:** Chapter 8, pp. 207-208  

### 8.3 Load only the core by default

**Rule:** Build the library so only the essential core is loaded by default and optional features are separate plugins.  
**Why:** When only the essential core loads by default, the library is simpler for new users to understand because the core is usually small enough to focus on. It is also usually faster, since startup and runtime costs are paid only for the plugins the user actually loads.  
**Reference:** Chapter 8, p. 208  

### 8.4 Charge users only for used features

**Rule:** Only make the user pay for the features they are using, and not for features they are not using.  
**Why:** If a feature is optional, users should not pay startup or runtime cost for it unless they load it. That is one of the main benefits of a plugin architecture.  
**Reference:** Chapter 8, p. 208  

### 8.5 Prefer include-based plugin systems

**Rule:** When choosing between include-based and prepend-based plugin systems, in general prefer an include-based plugin system.  
**Why:** Include-based plugins let users add normal instance methods and still call super for default behavior. Prepend-based systems can override user code in surprising ways, so include-based is generally cleaner.  
**Reference:** Chapter 8, p. 209  
**Example:**

```ruby
module Plugins::Cursing
  module BookMethods
    def checked_out_to=(user)
      user.curse! if @cursed
      super
    end
  end
end

Book.include(Plugins::Cursing::BookMethods)
```

### 8.6 Use plugin systems only when worth it

**Rule:** Only implement a plugin system when its benefit is worth the extra cognitive overhead.  
**Why:** Plugin systems add cognitive overhead, so they are justified only when the flexibility and modularity are worth that cost. Small libraries often do not need one.  
**Reference:** Chapter 8, pp. 212-213  

### 8.7 Make after_load idempotent

**Rule:** Design plugin after_load hooks to be idempotent if possible.  
**Why:** after_load hooks may run more than once or in processes that already loaded a plugin. Making them idempotent prevents duplicate initialization and odd state from repeated loads.  
**Reference:** Chapter 8, p. 217  
**Example:**

```ruby
def self.after_load(libry)
  [libry::Book, libry::User].each do |klass|
    klass.instance_exec { @tracked ||= [] }
  end
end
```

### 8.8 Load dependencies before plugins

**Rule:** Load a plugin's dependencies before loading the plugin itself.  
**Why:** If a plugin depends on another plugin, load the dependency first so the dependent plugin sees the methods it needs. Loading in the wrong order creates load-order bugs.  
**Reference:** Chapter 8, p. 218  

### 8.9 Make plugin loading easy

**Rule:** Make plugin loading easier for users by allowing a symbol that loads the file and resolves the plugin automatically.  
**Why:** Letting users load a plugin by symbol removes the burden of manually requiring files and remembering full module names. It makes the common case much simpler.  
**Reference:** Chapter 8, pp. 219-221  

### 8.10 Freeze classes after setup

**Rule:** As a library user, freeze classes after application setup is complete.  
**Why:** After setup, class-level configuration should usually stop changing. Freezing classes at that point catches accidental runtime mutation while still allowing explicitly mutable per-instance state.  
**Reference:** Chapter 8, p. 227  

### 8.11 Audit freeze behavior thoroughly

**Rule:** If you want the library to support globally frozen, locally mutable design, analyze every constant and instance variable to decide how freeze should handle it.  
**Why:** If you want freezing to work safely, you have to inspect every constant and instance variable. Some values should be frozen, some should remain mutable, and some are already effectively immutable.  
**Reference:** Chapter 8, pp. 227-228  

### 8.12 Implement freeze correctly in classes and plugins

**Rule:** Define freeze methods appropriately in your classes, and if plugins add instance variables, they should also define freeze handling and then call super.  
**Why:** If instances or plugin-added state need special freeze handling, define freeze so it accounts for that state and then call super. Otherwise frozen objects can still mutate internal state or freeze incorrectly.  
**Reference:** Chapter 8, pp. 228-229  
**Example:**

```ruby
def freeze
  @cache.freeze
  super
end
```

## Chapter 9: Metaprogramming and When to Use It

### 9.1 Use metaprogramming to remove repetition

**Rule:** Use metaprogramming to eliminate redundant code.  
**Why:** Redundant definitions are a good target for metaprogramming because Ruby lets you replace repeated method bodies with one generated definition. That keeps the code smaller and avoids manual duplication.  
**Reference:** Chapter 9, pp. 236-238  

### 9.2 Keep one-off metaprogramming local

**Rule:** If a metaprogramming pattern is only needed in one place, do it directly in the class to avoid unnecessary indirection and keep the definitions local.  
**Why:** If a metaprogramming pattern is only needed once, moving it into a module or helper adds indirection without real reuse. Keeping it in the class makes the definition easier to understand.  
**Reference:** Chapter 9, p. 238  
**Example:**

```ruby
class FooStruct
  %i[bar baz].each do |field|
    define_method(field) { @values[field] }
    define_method(:"#{field}=") { |value| @values[field] = value }
  end
end
```

### 9.3 Extract reusable metaprogramming into modules

**Rule:** If the same metaprogramming is needed in multiple classes, move the metaprogramming code into a module.  
**Why:** If the metaprogramming is only used once, keeping it in the class avoids unnecessary indirection and keeps the definition local. Once multiple classes need it, extracting it to a module lets you reuse it cleanly in one place.  
**Reference:** Chapter 9, pp. 238-239  

### 9.4 Use singleton classes for class-level methods

**Rule:** When metaprogramming class-level methods, operate on the class's singleton class.  
**Why:** When you are defining behavior on the class itself, the singleton class is where Ruby stores those methods. Using it keeps class-level metaprogramming aligned with Ruby's object model.  
**Reference:** Chapter 9, p. 241  

### 9.5 Reach for block-based metaprogramming first

**Rule:** In general, reach for block-based metaprogramming first, because it is the recommended approach in most cases.  
**Why:** Block-based metaprogramming keeps the code in ordinary Ruby and is usually easier to reason about than string- or eval-based approaches. That makes it the default choice in most cases.  
**Reference:** Chapter 9, pp. 242-243  

### 9.6 Use eval only for performance

**Rule:** Use eval-based metaprogramming only when you need the absolute fastest performance.  
**Why:** eval adds complexity and risk, so it should be a last-resort tool. It only earns its place when the performance gain is the deciding factor.  
**Reference:** Chapter 9, p. 245  

### 9.7 Do not eval untrusted data

**Rule:** Avoid eval-based metaprogramming with untrusted data, but if you absolutely must combine speed with untrusted input, use a whitelisting approach.  
**Why:** Eval can execute arbitrary Ruby, so untrusted input makes it dangerous. If you absolutely must combine speed with outside input, use a whitelisting approach instead.  
**Reference:** Chapter 9, pp. 245-246  
**Example:**

```ruby
if /\A[A-Za-z_][A-Za-z0-9_]*\z/.match?(name)
  Baz.class_eval "def #{name}; :foo end"
else
  Baz.define_method(name) { :foo }
end
```

### 9.8 Use method_missing only when required

**Rule:** Only use method_missing when it is required, such as when literally any method can be called and should work.  
**Why:** method_missing is appropriate only when the set of valid calls is genuinely open-ended. Otherwise it hides behavior that should be explicit.  
**Reference:** Chapter 9, pp. 246-247  

### 9.9 Prefer actual methods when names are known

**Rule:** When you know the valid methods upfront, prefer defining actual methods over using method_missing.  
**Why:** If the valid method names are already known, explicit methods are easier to understand and give clearer failures. That makes them the better default.  
**Reference:** Chapter 9, p. 247  
**Example:**

```ruby
class Struct50
  valid_fields.each do |field|
    define_method(field) { @fields[field] }
  end
end
```

### 9.10 Pair method_missing with respond_to_missing?

**Rule:** If you absolutely must use method_missing, also define respond_to_missing?.  
**Why:** If method_missing handles a call, respond_to_missing? should advertise that same capability so introspection stays accurate. Without it, respond_to? can give misleading results.  
**Reference:** Chapter 9, p. 248  
**Example:**

```ruby
def respond_to_missing?(name, include_private = false)
  dynamic_method_name?(name) || super
end
```

### 9.11 Use method_missing for very large method sets

**Rule:** Prefer method_missing over define_method only when the set of valid methods is very large and the memory and garbage-collector cost of defining them matters.  
**Why:** Defining many methods has real memory and garbage-collector cost, so method_missing only becomes attractive when that overhead matters. It is a trade-off for very large method sets, not the default choice.  
**Reference:** Chapter 9, p. 248  

## Chapter 10: Designing Useful Domain-Specific Languages

### 10.1 Design DSLs around usage

**Rule:** Focus DSL design on how the DSL will be used.  
**Why:** The structure of a DSL should follow the way people will actually use it, because that determines whether the interface helps or gets in the way. Starting from usage keeps the DSL focused on the real problem.  
**Reference:** Chapter 10, p. 252  

### 10.2 Add configuration DSLs for complex setup

**Rule:** If your library has significant configuration options, strongly consider adding a configuration DSL for it.  
**Why:** When a library has many configuration options, a configuration DSL gives users one obvious place to find and apply them. That is simpler than scattering setup across separate APIs.  
**Reference:** Chapter 10, p. 253  
**Example:**

```ruby
RSpec.configure do |config|
  config.drb = true
  config.drb_port = 24601
end
```

### 10.3 Avoid self-called writer methods

**Rule:** Avoid writer methods in cases where users will naturally call them on self.  
**Why:** Writer methods are awkward in self-oriented configuration because they require explicit self, and forgetting it can silently create locals instead of configuring the library. Avoiding that pattern prevents a subtle DSL mistake.  
**Reference:** Chapter 10, p. 254  
**Example:**

```ruby
self.timeout = 10 # calls the writer
timeout = 10      # creates a local variable
```

### 10.4 Keep configuration simple and documented

**Rule:** Make sure the library has a simple and well-documented way to configure it.  
**Why:** A configuration DSL is only useful if users can find it and understand it quickly. Keep configuration simple and documented so it stays the single place to look.  
**Reference:** Chapter 10, pp. 254-255  

### 10.5 Avoid APIs that require many complex objects

**Rule:** Avoid defining methods that require users to pass many complex objects if you can.  
**Why:** Passing nested arrays, hashes, or several command objects makes the API harder to use correctly. A block-based DSL is usually clearer and less error-prone.  
**Reference:** Chapter 10, p. 255  
**Example:**

```ruby
Foo.process_bars do |command|
  command.bar(:bar1, :baz2, 3, quux: 1)
  command.skip_check { |bar| bar.number == 5 }
  command.generate_names = true
end
```

### 10.6 Use command objects for reusable commands

**Rule:** When the same command needs to be passed to multiple separate methods, the command object approach is probably better than passing blocks.  
**Why:** Blocks are not as reusable when the same command has to be passed to multiple methods. A command object can be reused cleanly across those calls.  
**Reference:** Chapter 10, p. 256  

### 10.7 Let command object initializers use DSLs

**Rule:** When using the command object approach, it is often a good idea for the command object initializer to use a DSL.  
**Why:** Putting a DSL in the command object initializer gives you the readability of a block while keeping the command reusable. That can combine convenience with structure.  
**Reference:** Chapter 10, p. 256  

### 10.8 Reserve pure DSLs for the right cases

**Rule:** Pure DSL-style interfaces are not for every library and are best left for specific environments or simple cases.  
**Why:** A pure DSL is only a good fit when the library is meant to be used through that DSL itself, such as in constrained or simple environments. For broader APIs, the restriction is usually not worth it.  
**Reference:** Chapter 10, pp. 257-259  

### 10.9 Be careful with instance_exec DSLs

**Rule:** Using instance_exec for short blocks often results in user confusion and is often a bad idea.  
**Why:** instance_exec changes the block's context, which can surprise users who expect to reference surrounding locals or instance variables normally. That makes it easy to write a DSL that looks simple but behaves unexpectedly.  
**Reference:** Chapter 10, p. 264  
**Example:**

```ruby
@some_var = 10

DB[:table].where { column > @some_var }      # instance_exec changes self
DB[:table].where { |o| o.column > @some_var } # keeps the surrounding scope usable
```

### 10.10 Do not add DSLs just for brevity

**Rule:** Implementing a DSL just to reduce code verbosity is often a bad idea, so try hard to think of alternative approaches first.  
**Why:** Reducing verbosity alone is not enough justification for building a DSL, because the extra machinery may cost more than it saves. Look for other approaches first.  
**Reference:** Chapter 10, p. 264  

## Chapter 11: Testing to Ensure Your Code Works

### 11.1 Use ruby -c for syntax checks

**Rule:** For large libraries, use ruby -c to check source files for syntax errors.  
**Why:** ruby -c is a quick way to catch syntax problems across a large codebase before deeper testing. It gives you a cheap first pass over the source files.  
**Reference:** Chapter 11, pp. 268-269  

### 11.2 Disable gems when bulk syntax-checking

**Rule:** When syntax-checking many files, use --disable-gems with ruby -c.  
**Why:** --disable-gems avoids unnecessary RubyGems startup work, which makes bulk syntax scans faster. That matters when you are checking many files.  
**Reference:** Chapter 11, pp. 268-269  

### 11.3 Include warnings in syntax scans

**Rule:** Include the -w flag whenever you are scanning code for syntax errors so compilation warnings are reported too.  
**Why:** Warnings catch code that is syntactically valid but still suspicious, so they add useful signal to the syntax scan. Folding -w into that pass catches more problems early.  
**Reference:** Chapter 11, pp. 269-270  
**Example:**

```ruby
Dir['/path/to/dir/**/*.rb'].each do |file|
  system('ruby', '-wc', '--disable-gems', file)
end
```

### 11.4 Do not rely purely on manual testing

**Rule:** Do not rely purely on manual testing except for the small parts that are too complex or unreliable to test automatically.  
**Why:** Manual testing does not scale well and is too labor-intensive to be the main testing strategy. It should only remain where a small part is too hard or unreliable to automate.  
**Reference:** Chapter 11, pp. 270-271  

### 11.5 Review TDD designs after implementation

**Rule:** If you use TDD, review the finished implementation and add extra tests for the more complex areas that turned out to need them.  
**Why:** TDD can miss the places where the final implementation is actually complex, so the finished code needs a second look. Adding tests after implementation helps cover those areas.  
**Reference:** Chapter 11, pp. 275-276  

### 11.6 Use BDD only with helpful non-programmer specs

**Rule:** Use BDD only when non-programmers are helping write specifications and the specifications are good enough to justify the cost.  
**Why:** BDD pays off only when non-programmers are actually helping write useful specifications and the translation cost is worth it. Otherwise it becomes mostly wasted effort.  
**Reference:** Chapter 11, pp. 271-272  

### 11.7 Do not abstract the assertions themselves

**Rule:** Avoid abstracting the parts of specs that perform the actual testing.  
**Why:** Abstracting the actual assertion moves the important check away from the spec and makes failures harder to debug. Keep the testing action local.  
**Reference:** Chapter 11, p. 277  
**Example:**

```ruby
{bar: Bar, baz: Baz, quux: Quux}.each do |meth, klass|
  it "has #{meth} return a #{klass} instance" do
    _(Foo.new.send(meth)).must_be_kind_of(klass)
  end
end
```

### 11.8 Abstract setup only when repeated closely

**Rule:** Abstract setup code in tests only when the setup is identical or at least very similar across the cases.  
**Why:** Shared setup is worth abstracting only when it is identical or very similar across many specs. Avoid abstracting the part that actually performs the test.  
**Reference:** Chapter 11, p. 277  

### 11.9 Prefer model tests unless speed is critical

**Rule:** Unless you are sure you need the extra speed, stick to model tests instead of pure unit tests.  
**Why:** Pure unit tests are brittle because they mock dependencies, while model tests stay closer to real behavior. Use the faster unit style only when you truly need the extra speed.  
**Reference:** Chapter 11, p. 280  

### 11.10 Prioritize acceptance tests for web apps

**Rule:** For web applications, prioritize acceptance tests first, with robust model tests especially for cases the acceptance tests do not cover.  
**Why:** For web apps, the highest-level test gives the strongest confidence in user-facing behavior, so acceptance tests should come first. Model tests still matter, especially for cases the acceptance tests miss.  
**Reference:** Chapter 11, pp. 280-281  

### 11.11 Do not trust 100% coverage

**Rule:** Do not treat 100% code coverage as meaningful proof that the code is well tested.  
**Why:** Coverage only tells you what executed, not whether the tests asserted the right behavior. Full coverage can still hide broken or useless tests, so it is only a rough signal.  
**Reference:** Chapter 11, pp. 281-282  
**Example:**

```ruby
describe Foo do
  it "#branch should return the value of bar" do
    Foo.new.branch(0) rescue nil
    Foo.new.branch(2) rescue nil
  end
end
```

## Chapter 12: Handling Change

### 12.1 Abstract repeated changes

**Rule:** When you are making the same change in two or more places for the same reason, add an abstraction for that type of change.  
**Why:** When the same change is made in multiple places for the same reason, an abstraction reduces duplication and centralizes the behavior. That is the main case where refactoring into a shared unit helps.  
**Reference:** Chapter 12, p. 286  

### 12.2 Remove unnecessary abstractions

**Rule:** When an abstraction is no longer needed, remove it and inline the behavior where it is used.  
**Why:** If an abstraction is no longer earning its keep, inlining it simplifies the code and removes maintenance cost. Unnecessary abstraction is something to eliminate.  
**Reference:** Chapter 12, p. 286  

### 12.3 Optimize only when performance matters

**Rule:** Unless performance is actually a concern, such as in a critical path, do not refactor just to make code as fast as possible.  
**Why:** Optimization refactoring is only worth it when the code is in a critical path or otherwise performance-sensitive. If performance is not a concern, the extra work is not justified.  
**Reference:** Chapter 12, p. 286  

### 12.4 Strengthen tests before refactoring

**Rule:** Before refactoring, get the tests into a good enough shape that you are comfortable they will catch bugs introduced during the refactor.  
**Why:** Refactoring is safest when the tests already catch regressions, because otherwise you can change behavior without noticing. Strengthening the tests first reduces that risk.  
**Reference:** Chapter 12, p. 287  

### 12.5 Refactor with the simplest working change

**Rule:** After you have confidence in the test suite, refactor by doing the simplest thing that could possibly work.  
**Why:** Doing the smallest change that works keeps the refactor understandable and makes it easier to see when something broke. The safest refactoring path is usually the simplest working step.  
**Reference:** Chapter 12, p. 287  

### 12.6 Change one use at a time

**Rule:** When deabstracting repeated uses, change the first remaining use, run the tests, and then repeat for the next remaining use.  
**Why:** Changing one remaining use at a time and running tests in between keeps the search space small if something breaks. That makes refactoring failures much easier to isolate.  
**Reference:** Chapter 12, p. 287  

### 12.7 If batching changes, test early and again later

**Rule:** If you take the shortcut of making multiple refactoring changes first, test after the first change, after the third change, and again at the end.  
**Why:** If you batch multiple refactoring changes, test after the first change, after the third, and again at the end because failures usually show up early. That limits how much work you have to unwind.  
**Reference:** Chapter 12, pp. 287-288  

### 12.8 Do not refactor without a clear reason

**Rule:** Do not refactor just because you do not like the design; be able to state the problems with the current design and why refactoring is needed.  
**Why:** Refactoring introduces risk, so you should be able to name the concrete problem you are solving before you start. Disliking the current design is not enough by itself.  
**Reference:** Chapter 12, pp. 287-288  

### 12.9 Refactor as late as possible

**Rule:** Refactor as late as possible and only as needed to solve actual issues you are experiencing in your use of the code.  
**Why:** Waiting to refactor until you really need the change avoids creating work and bugs without solving an actual problem. Refactor as late as possible and only as needed.  
**Reference:** Chapter 12, p. 288  

### 12.10 Keep extracted methods useful and easy to use

**Rule:** When extracting a method, make sure it captures the repetitive behavior and still allows for easy use.  
**Why:** An extracted method should remove repetition without becoming awkward to call. The extracted method needs to fit the actual responsibility, not just the repeated shape.  
**Reference:** Chapter 12, p. 290  

### 12.11 Keep separate helpers only when they help separately

**Rule:** Keep an extracted helper such as checkout separate only if you have a real need to call it separately; otherwise combine it into the more specific extracted method.  
**Why:** A helper is only worth keeping separate if there is a real need to call it on its own. Otherwise, folding it into the more specific method avoids extra surface area.  
**Reference:** Chapter 12, p. 293  

### 12.12 Weigh class extraction against overhead

**Rule:** Carefully consider the benefit of extracting a class against the extra cognitive overhead of adding another class.  
**Why:** Extracting a class can improve organization, but it also adds another concept callers have to understand. Do it only when that extra structure is worth the cost.  
**Reference:** Chapter 12, p. 293  

### 12.13 Preserve compatibility when callers cannot change together

**Rule:** If library consumers cannot all be changed at the same time, keep backward compatibility when extracting classes or changing APIs.  
**Why:** If all callers cannot be updated at the same time, changing the API all at once will break users. Preserving compatibility avoids that coordination problem.  
**Reference:** Chapter 12, p. 296  

### 12.14 Refactor before implementing new features

**Rule:** When a new feature requires refactoring, always refactor first, then test and commit the refactoring before implementing the feature.  
**Why:** The methodical approach separates refactoring failures from feature failures, which makes debugging much easier. Complete and test the refactor before starting the feature.  
**Reference:** Chapter 12, p. 301  

### 12.15 Use rich deprecation warnings for methods

**Rule:** When deprecating a method, include the method name via __callee__, use uplevel: 1, and in Ruby 3 preferably use category: :deprecated in the warning.  
**Why:** Including the method name, caller location, and deprecation category makes it easier for users to find and fix the call site. The warning is meant to be specific enough to act on quickly.  
**Reference:** Chapter 12, p. 302  
**Example:**

```ruby
def method_to_be_removed
  warn("#{__callee__} is deprecated", uplevel: 1, category: :deprecated)
  # ...
end
```

### 12.16 Use a private alias for internal deprecated calls

**Rule:** If a deprecated method must still be called internally until removal, create a private alias without the warning and switch internal callers to it.  
**Why:** If internal code still needs the old behavior, a private alias lets you avoid warning spam while keeping the public deprecated entry point. That makes internal migration possible before removal.  
**Reference:** Chapter 12, p. 303  
**Example:**

```ruby
def method_to_be_removed
  warn("#{__callee__} is deprecated", uplevel: 1, category: :deprecated)
  _method_to_be_removed
end

private def _method_to_be_removed
  # ...
end
```

### 12.17 Keep deprecations until the next major version

**Rule:** Keep features with deprecation warnings in the library until the next major version is released.  
**Why:** Removing deprecated features too early breaks users who have not had time to migrate. Keep them through the next major release, then remove them.  
**Reference:** Chapter 12, p. 305  

## Chapter 13: Using Common Design Patterns

### 13.1 Prefer simpler singleton idioms

**Rule:** In Ruby, rarely use the singleton library; prefer singleton methods on an existing object, extending an object with a module, or using an Object instance constant.  
**Why:** Ruby rarely needs the singleton library because singleton methods, extending an object with a module, or a constant Object instance cover the same use case more directly. The library adds little beyond what Ruby already makes easy.  
**Reference:** Chapter 13, p. 314  
**Example:**

```ruby
OnlyOne = Object.new

def OnlyOne.foo
  :foo
end
```

### 13.2 Make null objects match the real API

**Rule:** To implement the null object pattern correctly, the null object must implement the same methods as the missing object and return the same types those methods would return on the real object.  
**Why:** A null object only works when it really behaves like the missing object: it must implement the same methods and return the same kinds of values. Otherwise callers still need special-case logic and the pattern stops being transparent.  
**Reference:** Chapter 13, p. 318  
**Example:**

```ruby
class NullEmployee
  def name
    ""
  end

  def position
    ""
  end

  def phone
    ""
  end
end
```

### 13.3 Use null objects only when they act like real objects

**Rule:** Avoid the null object pattern if you have even a small percentage of cases where you check for a real object versus a null object; in those cases, use the lonely operator instead. Use the null object pattern only if you can always or almost always treat the null object as a real object.  
**Why:** If you still need to distinguish a real object from a null object, the pattern is adding complexity instead of removing it. In those cases, the lonely operator is a better fit because you are explicitly handling the missing-object case.  
**Reference:** Chapter 13, p. 324  

### 13.4 Avoid null objects in hot code

**Rule:** Avoid the null object pattern in performance-sensitive code, even if it would otherwise be a good fit.  
**Why:** Null objects allocate and are later garbage-collected, while nil is an immediate object and costs no extra memory. That overhead makes the pattern a poor choice in performance-sensitive code even when it is otherwise a good fit.  
**Reference:** Chapter 13, p. 324  

### 13.5 Keep visitor dispatch in the visitor

**Rule:** When applying the visitor pattern in Ruby, avoid the classic approach that adds per-visitor methods to the visited classes; use a modified visitor pattern where the visitor class handles dispatch itself.  
**Why:** The classic visitor approach pushes per-visitor methods onto the visited classes, which is awkward in Ruby and especially awkward for classes you do not own. A modified visitor keeps dispatch inside the visitor class instead.  
**Reference:** Chapter 13, p. 325  

### 13.6 Scale visitor dispatch by pattern count

**Rule:** Use case-based visitor dispatch for small numbers of patterns, but switch to hash-based dispatch when you have a very large number of patterns.  
**Why:** A case-based visitor is simple and fine when the number of patterns is small, but it scales poorly as the set grows. Hash-based dispatch is better once the number of supported patterns gets large.  
**Reference:** Chapter 13, pp. 326-327  

### 13.7 Support subclasses in hashed visitors

**Rule:** When using hash-based visitor dispatch, walk up the superclass chain so subclass instances are supported instead of violating Liskov substitution.  
**Why:** Exact-class hash dispatch breaks subclasses, so subclass instances can be rejected even when they should work. Walking up the superclass chain preserves substitution and makes the visitor behave more correctly.  
**Reference:** Chapter 13, p. 328  
**Example:**

```ruby
class HashedArbitraryVisitor
  def visit(obj)
    klass = obj.class

    while klass
      if meth = DISPATCH[klass]
        return send(meth, obj)
      end
      klass = klass.superclass
    end

    raise ArgumentError, "unsupported object visited"
  end
end
```

## Chapter 14: Optimizing Your Library

### 14.1 Prefer simpler code until speed is proven necessary

**Rule:** Avoid switching to a more complex approach just because you think it will be faster; in Ruby, prefer the simpler approach unless the library has been proven too slow.  
**Why:** Ruby usually rewards the simpler approach unless you have proved the code is too slow. Reaching for a more complex design before you have evidence just increases maintenance cost without a guaranteed gain.  
**Reference:** Chapter 14, pp. 336-337  

### 14.2 Profile instead of guessing

**Rule:** Do not guess where the slow parts of a library are; profile the library to find them.  
**Why:** Guessing where the bottleneck is is usually wrong, even for experienced Ruby programmers. Profiling is the way to find the real hot spots instead of optimizing the wrong code.  
**Reference:** Chapter 14, p. 337  
**Example:**

```ruby
result = RubyProf.profile do
  # run the use case
end

RubyProf::FlatPrinter.new(result).print(STDOUT, {})
```

### 14.3 Make sure code works before profiling

**Rule:** Before profiling any code, make sure it works.  
**Why:** Profiling only makes sense for code that already works, because otherwise you are measuring broken behavior instead of a valid baseline. Correctness comes first, then performance analysis.  
**Reference:** Chapter 14, p. 338  

### 14.4 Profile the real use case

**Rule:** Make sure what you profile matches how the library is typically used, or you may optimize for the wrong use case and make performance worse.  
**Why:** The profile has to match how the library is actually used, or you may optimize the wrong path and make the real workload slower. A fast result for an unusual scenario is not useful if the common scenario gets worse.  
**Reference:** Chapter 14, p. 340  

### 14.5 Benchmark before and after optimizing

**Rule:** Before optimizing, create a real benchmark baseline, and compare against it after optimization. Use enough iterations to make the benchmark meaningful.  
**Why:** Profiling shows where time is going, but it does not prove that a change improved real performance. A benchmark baseline before and after the optimization, using enough iterations to be meaningful or a tool such as benchmark-ips, is what tells you whether the change helped.  
**Reference:** Chapter 14, pp. 340-341  
**Example:**

```ruby
require 'benchmark/ips'

Benchmark.ips do |x|
  x.report("MultiplyProf") do
    mp = MultiplyProf.new([2.4r, 4.2r])
    mp.integer
    mp.float
    mp.rational
  end
end
```

### 14.6 Ignore warmup numbers in benchmark-ips

**Rule:** When using benchmark-ips, ignore the Warming up number in most cases and use the Calculating number as the baseline.  
**Why:** With benchmark-ips, the warming-up phase is mostly there to get the code and Ruby runtime ready. The Calculating number is the one you use as the real baseline.  
**Reference:** Chapter 14, p. 342  
**Note:** Applies to benchmark-ips output.  

### 14.7 Use attr_reader when reader speed matters

**Rule:** If speed is important for simple reader methods, use attr_reader, because Ruby's virtual machine executes attr_reader methods faster than methods defined with def.  
**Why:** For hot simple readers, attr_reader is faster than writing the method with def because Ruby can execute it more efficiently. That makes it the better choice when the method is purely a reader and speed matters.  
**Reference:** Chapter 14, p. 347  
**Example:**

```ruby
attr_reader :name
```

### 14.8 Benchmark production-like usage

**Rule:** Make benchmarks reflect how the library is actually used; when possible, use actual production use cases or cases similar to production use.  
**Why:** Benchmarks should reflect the way the library is actually used, or at least something very close to it. A benchmark that does not match production use can push you toward the wrong optimization.  
**Reference:** Chapter 14, p. 348  

### 14.9 Recheck micro-optimizations on new Ruby releases

**Rule:** If you rely on Ruby micro-optimizations, recheck that they are still faster with each new Ruby release.  
**Why:** Ruby VM optimizations change across releases, so a micro-optimization that helped on one version may stop helping later. If you rely on one, remeasure it on each new Ruby release.  
**Reference:** Chapter 14, p. 350  
**Example:**

```ruby
array[0]
array[-1]

# Recheck on each Ruby release before replacing:
array.first
array.last
```

### 14.10 Use parser tricks only in extreme hot paths

**Rule:** Use the return-from-default-argument optimization hack only in the most performance-sensitive cases, and leave a comment explaining what it does and why the performance need justifies it.  
**Why:** The return-from-default-argument trick is only worth using in very performance-sensitive code. It is obscure enough that the code should document why it exists right next to the trick.  
**Reference:** Chapter 14, pp. 350-351  
**Note:** For the return-in-default-argument optimization.  
**Example:**

```ruby
def foo(bar = nil || (return :bar))
  :foo
end
```

### 14.11 Use Ruby's C API for extension memory management

**Rule:** If you implement a C extension and it is at all possible, use Ruby's C API for memory management instead of managing memory manually.  
**Why:** If you write a C extension, using Ruby's C API for memory management reduces the risk of leaks and other memory mistakes. Manual memory management is much easier to get wrong.  
**Reference:** Chapter 14, p. 352  

## Chapter 15: The Database Is Key

### 15.1 Spend most design time on data and access patterns

**Rule:** When designing an application, spend the majority of the time thinking about the data you will store, your access patterns, and the indexes needed to make those access patterns fast.  
**Why:** The database design work that pays off most is understanding the data, the access patterns, and the indexes that support those accesses. Spending time there matters more than chasing database technology details first.  
**Reference:** Chapter 15, p. 356  

### 15.2 Choose the most robust database that fits

**Rule:** Choose the most robust database that meets the needs of your application.  
**Why:** The most robust database that meets the application's needs is the safest choice because it minimizes operational and design risk. Picking a less capable database only makes sense when the application really needs it.  
**Reference:** Chapter 15, p. 357  

### 15.3 Prefer relational databases for most applications

**Rule:** For the vast majority of applications, use a relational database.  
**Why:** For the vast majority of applications, a relational database is the best fit because its explicit schema design pays back over the life of the application. Other options are exceptions rather than defaults.  
**Reference:** Chapter 15, p. 357  

### 15.4 Use CHECK constraints with SQLite

**Rule:** If you must use SQLite, use CHECK constraints as much as possible to enforce database types.  
**Why:** SQLite treats types as recommendations, so you need CHECK constraints if you want the database to enforce them. That keeps invalid values from slipping through when the application makes a mistake.  
**Reference:** Chapter 15, p. 357  
**Example:**

```sql
CREATE TABLE items (
  price INTEGER NOT NULL CHECK (typeof(price) = 'integer')
);
```

### 15.5 Start with a normalized design

**Rule:** Start with a normalized database design: always have a primary key, keep a single value per column, avoid duplicate columns or repeated data, and keep columns dependent on the primary key.  
**Why:** A normalized design starts from primary keys, single-valued columns, no repeated data, and columns that depend only on the key. That is usually the simplest design to insert, update, and delete.  
**Reference:** Chapter 15, p. 358  

### 15.6 Denormalize only for proven performance needs

**Rule:** Denormalize a database design only as a performance optimization, and only after profiling and benchmarking show the problem is due to database queries. When measuring, try to use a copy of the production database.  
**Why:** Denormalization is only justified as a performance optimization after profiling and benchmarking show that database queries are the real bottleneck. Test with data close to production before committing to it.  
**Reference:** Chapter 15, pp. 358-359  

### 15.7 Keep tables as small as necessary

**Rule:** Design database tables to be as small as possible. Collect only the information the application needs, and do not add speculative columns just in case they might be useful later.  
**Why:** Tables should stay as small as possible because you should only store information the application actually needs. Speculative columns increase size and complexity without proven benefit.  
**Reference:** Chapter 15, p. 359  

### 15.8 Design indexes around access patterns

**Rule:** Design indexes around how the data will be accessed, add only the indexes you need, and consider whether a composite index with the target column first is a better choice than a single-column index.  
**Why:** Indexes should follow the way the data is actually queried, and you should add only the indexes you need because every index has a write cost. Composite indexes can often cover more than one access pattern.  
**Reference:** Chapter 15, p. 360  

### 15.9 Enforce referential integrity with foreign keys

**Rule:** Enforce referential integrity with foreign keys whenever you can, and avoid features that prevent enforcing referential integrity except in rare cases.  
**Why:** Foreign keys are the default way to enforce referential integrity, because otherwise orphaned references eventually appear. Features such as polymorphic associations get in the way of that enforcement, so they should be avoided except in rare cases.  
**Reference:** Chapter 15, p. 360  

### 15.10 Push set-based work into the database

**Rule:** When possible, use database functions or database operations to perform work in the database instead of reading rows, processing them in Ruby, and writing them back one by one.  
**Why:** Database-side operations are usually much faster than pulling rows into Ruby, processing them one by one, and writing them back. When the database can do the work directly, it should.  
**Reference:** Chapter 15, p. 361  
**Example:**

```sql
SELECT first_name || ' ' || last_name FROM names;
```

### 15.11 Default to NOT NULL

**Rule:** Use NOT NULL constraints on columns that do not need NULL values, and almost always default to NOT NULL unless you are sure the column must store NULL.  
**Why:** NOT NULL should be the default because columns that do not need NULL values should not accept them. If missing data is common, consider moving that data to a separate table instead.  
**Reference:** Chapter 15, p. 361  

### 15.12 Enforce values and uniqueness in the database

**Rule:** Use database constraints and indexes to enforce consistency, including CHECK constraints for allowed values and UNIQUE or partial unique indexes for uniqueness, instead of relying solely on application-layer validations.  
**Why:** Database constraints and unique indexes enforce consistency even when the model layer is bypassed. That is more reliable than trusting application-level validations alone.  
**Reference:** Chapter 15, pp. 361-362  

### 15.13 Use triggers for cross-table consistency

**Rule:** Use database triggers to enforce consistency across multiple tables, and do not rely solely on application-layer hooks for that job.  
**Why:** Cross-table consistency belongs in database triggers because application hooks cannot catch every case and are subject to race conditions. The database is the right place to enforce invariants that span tables.  
**Reference:** Chapter 15, p. 362  

### 15.14 Use a model layer in almost all applications

**Rule:** Except in rare cases where you need the absolute maximum performance and are coding directly against the database driver, use a model layer or other database abstraction layer.  
**Why:** A model layer is usually worth using because it gives you a safer abstraction without giving up much, and direct driver access is a rare special case. Only maximum-performance edge cases justify skipping it.  
**Reference:** Chapter 15, p. 362  

### 15.15 Catch database errors early and still expect exceptions

**Rule:** Catch database errors as soon as possible, ideally by validating before sending queries, and always be prepared to handle exceptions raised by the database driver when saving model instances.  
**Why:** You should validate before sending queries when possible, but you still need to handle database-driver exceptions when saving. Early validation is ideal, not a substitute for exception handling.  
**Reference:** Chapter 15, pp. 364-365  
**Example:**

```ruby
# Active Record default: failure can be a false return value.
model_instance.save # => true or false

# Sequel default: failure raises.
model_instance.save # => model, or raises Sequel::ValidationFailed
```

## Chapter 16: Web Application Design Principles

### 16.1 Use client-side design only when interactivity requires it

**Rule:** Use a mostly client-side application when a page requires a high level of interactivity, but for most line-of-business, form-based applications, a mostly server-side application works well.  
**Why:** Mostly client-side applications make sense when the page needs a high level of interactivity, but most form-based line-of-business applications do well on the server. Server-side rendering is the default for typical business web apps.  
**Reference:** Chapter 16, pp. 369-370  

### 16.2 Use Opal only for a full client-side commitment

**Rule:** Use Opal only if you plan to build the entire client-side application around it; using it for a small part of the application does not make much sense.  
**Why:** Opal only makes sense when the client-side application is built around it end to end. Using it for a small part of the app adds complexity without enough benefit.  
**Reference:** Chapter 16, p. 369  

### 16.3 Keep sensitive logic on the server

**Rule:** In client-side web applications, keep all database access and anything security-sensitive on the server side, because the client cannot be trusted.  
**Why:** All database access and security-sensitive behavior must stay on the server because the client cannot be trusted. That is the core security boundary in a client-side application.  
**Reference:** Chapter 16, p. 370  

### 16.4 Use nested URLs for multi-level access checks

**Rule:** When access checks need to be done at multiple levels, a nested URL path structure generally makes more sense than a flat one.  
**Why:** Nested URLs are a better fit when access checks happen at multiple levels, because the hierarchy in the path carries the dependency information. That makes it easier to enforce authorization during routing.  
**Reference:** Chapter 16, p. 376  
**Example:**

```ruby
class App < Roda
  route do |r|
    r.on 'forums', Integer do |forum_id|
      forum = Forum[forum_id]
      unless forum.allow_access?(current_user_id)
        response.status = 403
        r.halt
      end
    end
  end
end
```

### 16.5 Choose structure intentionally

**Rule:** Choose an intentional application structure based on the application's specific requirements.  
**Why:** The application structure should be chosen intentionally from the requirements instead of by habit. Structure should reflect how the system actually needs to work.  
**Reference:** Chapter 16, p. 376  

### 16.6 Use island chains only when the conditions fit

**Rule:** Use the island chain approach only when you generally have different types of users and can benefit from separate interfaces and security domains.  
**Why:** The island chain approach only makes sense when there are different types of users and a real benefit from separate interfaces and security domains. Without that separation, the overhead is not justified.  
**Reference:** Chapter 16, p. 377  

### 16.7 Use Rails only for monoliths

**Rule:** Use Rails only if you want to commit to the monolith approach.  
**Why:** Rails fits the monolith approach well, but its overhead and design make it a poor choice for microservices or island chains. If you choose Rails, you are effectively choosing a monolith.  
**Reference:** Chapter 16, p. 377  

## Chapter 17: Robust Web Application Security

### 17.1 Be careful with gems, especially C extensions

**Rule:** Be careful when using gems, especially gems with C extensions, because they can introduce security issues into the application.  
**Why:** Gems can introduce security issues, and gems with C extensions deserve extra care because they can inherit low-level vulnerabilities and often receive less scrutiny than Ruby itself. Be careful with any gem, not just the obvious risky ones.  
**Reference:** Chapter 17, p. 380  

### 17.2 Never trust input

**Rule:** Never trust input given by users in a web application.  
**Why:** User input in a web application should never be trusted because it can be used to trigger behavior you did not intend. A parameter can become dangerous when it is allowed to select behavior directly.  
**Reference:** Chapter 17, p. 381  

### 17.3 Use whitelists instead of blacklists

**Rule:** Do not try to forbid what is known to be bad with a blacklist. Only allow what you know to be good with a whitelist.  
**Why:** A blacklist is fragile because attackers can often find another bad value that was not blocked. A whitelist is safer because only known-good input is accepted.  
**Reference:** Chapter 17, p. 382  
**Example:**

```ruby
allowed = %w[html json]
halt 400 unless allowed.include?(params['format'])
```

### 17.4 Convert parameters to expected types

**Rule:** Convert parameters received by the web application into the expected type, or have the framework typecast them for you.  
**Why:** Parameters should be converted to the expected type, or typecast by the framework, because Rack parameters can come through as arrays or hashes as well as strings. Without that step, security and correctness problems can follow.  
**Reference:** Chapter 17, p. 383  
**Example:**

```ruby
r.post do
  next unless %w[type color].include?(field)
  FRUITS[fruit_id].send("#{field}=", r.params['value'].to_s)
  r.redirect
end
```

### 17.5 Make access-control hooks fail closed

**Rule:** For Rails access-control hooks, prefer before_action with except: over conditional only: lists so missing updates fail closed instead of fail open.  
**Why:** In Rails, conditional before_action checks with only: are fail-open, so missing an update can leave a sensitive action unprotected. Using except: is safer because a forgotten update fails closed instead.  
**Reference:** Chapter 17, p. 385  
**Example:**

```ruby
class FooController < ApplicationController
  before_action :check_access, except: [:index, :bars]
end
```

### 17.6 Whitelist skipped access-control actions

**Rule:** When conditionally skipping a before_action in Rails, use skip_before_action with only: so the skip list is a fail-closed whitelist.  
**Why:** When skipping a before_action conditionally, only: gives you a fail-closed whitelist of what should be skipped. That is safer than a broader skip list that can silently miss a protected action.  
**Reference:** Chapter 17, p. 385  
**Example:**

```ruby
class BarController < ApplicationController
  skip_before_action :require_login, only: [:index, :bars]
end
```

### 17.7 Enable automatic escaping by default

**Rule:** If you are using Roda or Sinatra with ERB, enable automatic escaping by default and require explicit unescaped output only where needed.  
**Why:** For Roda and Sinatra, automatic ERB escaping by default is the safest setup because it prevents script injection unless you explicitly opt out. Treat that as the recommended default behavior.  
**Reference:** Chapter 17, p. 388  
**Example:**

```ruby
require 'erubi'
set :erb, escape_html: true

Roda.plugin :render, escape: true
```

### 17.8 Set a strict Content Security Policy

**Rule:** Set a strict Content-Security-Policy header for pages served by the application to mitigate the damage from script injection.  
**Why:** A strict Content-Security-Policy reduces the damage script injection can do by preventing inline scripts and limiting where code may load from. It adds a useful second layer even when escaping is already in place.  
**Reference:** Chapter 17, p. 388  
**Example:**

```ruby
response['Content-Security-Policy'] = "script-src 'self'"
```

### 17.9 Let Active Record interpolate safely

**Rule:** When using Active Record, always let Active Record handle SQL interpolation safely instead of passing already interpolated SQL strings.  
**Why:** With Active Record, raw interpolated SQL is the dangerous case; the safe pattern is to let Active Record handle interpolation placeholders. That avoids turning attacker input into executable SQL.  
**Reference:** Chapter 17, p. 389  
**Example:**

```ruby
User.where('name = ?', params[:name])
```

### 17.10 Assume compromise in high-security environments

**Rule:** In a high-security environment, assume the application will be compromised at some point, and focus on making compromise difficult and limiting the damage it can do.  
**Why:** High-security environments assume compromise will eventually happen, so the goal becomes limiting what an attacker can do and shrinking the damage radius. That is the defense-in-depth framing.  
**Reference:** Chapter 17, p. 391  

### 17.11 Give the application minimal database access

**Rule:** Run the application with a database user that has only the minimal permissions necessary, and separate the application into security domains when needed to make those limits meaningful.  
**Why:** Limiting database permissions only matters if the application is structured so those limits are actually meaningful. Use minimal permissions and, when needed, separate security domains to make them effective.  
**Reference:** Chapter 17, p. 391  

### 17.12 Use SECURITY DEFINER for specific elevated operations

**Rule:** When an application user needs only a specific kind of partial access to a table, define a SECURITY DEFINER database function instead of granting broader table permissions.  
**Why:** When only a narrow kind of table access is needed, a SECURITY DEFINER function lets you grant that specific operation without granting broad table permissions. It exposes partial access safely.  
**Reference:** Chapter 17, p. 392  

### 17.13 Allow only the network access you need

**Rule:** Use internal firewalling so the application can access only specifically allowed network locations, and limit outgoing connections to the minimum needed.  
**Why:** Internal firewalling limits the network locations the application can reach, which helps prevent a compromised app from attacking other internal services. Allow only the minimum outbound access needed.  
**Reference:** Chapter 17, p. 392  

### 17.14 Chroot before serving requests

**Rule:** If you use Process.chroot, load the application first, call chroot before accepting requests, and then drop superuser permissions and switch to the application's user.  
**Why:** If you use Process.chroot, the application must be loaded first, then chroot must happen before requests are accepted, and only after that should you drop root and switch users. That ordering is what makes the restriction workable.  
**Reference:** Chapter 17, p. 393  
**Example:**

```ruby
Process.chroot(app_directory)
# Drop superuser permissions before accepting requests.
```

### 17.15 Limit filesystem access after startup

**Rule:** After application startup, restrict filesystem access to only what the application still needs.  
**Why:** After startup, filesystem access should be reduced to only what the application still needs so a compromise cannot freely read or modify the rest of the system. OpenBSD-style controls such as unveil are the model.  
**Reference:** Chapter 17, p. 394  
**Note:** OpenBSD-specific via unveil.  
**Example:**

```ruby
require 'unveil'

Pledge.unveil('views' => 'r')
```

### 17.16 Limit system calls after startup

**Rule:** After application startup, restrict the allowed system calls to only those the application still needs.  
**Why:** After startup, system call access should be narrowed to the minimum required so an attacker cannot use unnecessary kernel interfaces. OpenBSD pledge is the example of this kind of fail-closed control.  
**Reference:** Chapter 17, p. 395  
**Note:** OpenBSD-specific via pledge.  
**Example:**

```ruby
require 'pledge'

Pledge.pledge('rpath inet unix')
```
