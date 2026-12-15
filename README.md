mruby-stringio
===

[![CI](https://github.com/ksss/mruby-stringio/workflows/CI/badge.svg)](https://github.com/ksss/mruby-stringio/actions)

> [!IMPORTANT]
> **This repository is deprecated.** mruby-stringio has been merged into mruby itself as [`mrbgems/mruby-stringio`](https://github.com/mruby/mruby/tree/master/mrbgems/mruby-stringio) ([mruby/mruby#8053](https://github.com/mruby/mruby/pull/8053)), and this repository will be archived.
>
> Please send bug reports and pull requests to [mruby/mruby](https://github.com/mruby/mruby) instead of here.
>
> With an mruby that includes it, use the bundled gem in your build configuration:
>
> ```ruby
> conf.gem core: 'mruby-stringio'
> ```

```ruby
io = StringIO.new
io.puts "Hello World"
io.string #=> "Hello World\n"
```
