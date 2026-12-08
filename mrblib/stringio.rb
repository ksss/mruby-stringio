class StringIO
  include Enumerable

  READABLE  = 0x0001
  WRITABLE  = 0x0002
  READWRITE = READABLE | WRITABLE
  BINMODE   = 0x0004
  APPEND    = 0x0040
  CREATE    = 0x0080
  TRUNC     = 0x0800
  DEFAULT_RS = "\n"

  class << self
    # Without a block, the same as new. With one, the value of the block,
    # and the StringIO is closed and lets go of its string after it.
    def open(*args, &block)
      instance = new(*args)
      return instance unless block
      begin
        block.call instance
      ensure
        instance.close unless instance.closed?
        instance.__send__(:__release)
      end
    end
  end

  attr_reader :string

  # Reads and writes str from its start; a frozen str is read only.
  def string=(str)
    raise TypeError, "no implicit conversion of #{str.class} into String" unless str.is_a?(String)
    self.pos = 0
    self.lineno = 0
    @flags = str.frozen? ? READABLE : READWRITE
    @string = str
  end

  alias_method :tell, :pos

  alias_method :__write, :write
  private :__write

  # Writes each object as a String, and answers the number of bytes.
  def write(*objs)
    n = 0
    objs.each do |obj|
      n += __write(obj)
    end
    n
  end

  def <<(obj)
    write obj
    self
  end

  def printf(format_string, *args)
    write format(format_string, *args)
    nil
  end

  def print(*strings)
    strings.each do |string|
      str = string.to_s
      write str
    end
    nil
  end

  def puts(*strings)
    if strings.length == 0
      write DEFAULT_RS
      return nil
    end

    strings.each do |string|
      __puts(string)
    end
    nil
  end

  def read_nonblock(*args)
    option = { exception: true }
    if Hash === args.last
      option = args.pop
      if !option.key?(:exception)
        option[:exception] = true
      end
    end

    if args.length == 0
      raise ArgumentError, "wrong number of arguments (given 0, expected 1..2)"
    end

    str = read(*args)
    if str.nil?
      if option[:exception]
        raise EOFError, "end of file reached"
      else
        nil
      end
    end
    str
  end

  def write_nonblock(*args)
    case args.last
    when Hash, NilClass
      args.pop
    end
    write(*args)
  end

  def sysread(*args)
    str = read(*args)
    if str == nil
      raise EOFError, "end of file reached"
    end
    str
  end

  def readchar
    c = getc
    raise EOFError, 'end of file reached' if c.nil?
    c
  end

  def ungetc(str)
    raise FrozenError, "can't modify frozen String" if frozen?
    raise IOError, "not modifiable string" unless !string.frozen?
    raise IOError, "not opened for reading" unless (@flags & READABLE) == READABLE
    raise TypeError, "expect String, got #{str.class}" unless str.is_a?(String)
    raise "Unsupported: Please send PR" unless pos < string.length
    s = pos - str.length
    s = 0 if s < 0
    len = pos
    len = str.length if str.length < pos
    self.pos = s
    string[s, len] = str
    nil
  end

  def each(*args, &block)
    return to_enum :each unless block
    while line = gets(*args)
      block.call(line)
    end
  end
  alias each_line each

  def fileno
    nil
  end

  private

  # StringIO.open lets go of the string after its block
  def __release
    @string = nil
  end

  # An Array puts each of its elements, and an empty one nothing.
  def __puts(obj)
    if obj.is_a?(Array)
      obj.each do |o|
        __puts(o)
      end
      return
    end
    str = obj.to_s
    write str
    if str.length == 0 || str[str.length-1] != DEFAULT_RS
      write DEFAULT_RS
    end
  end

  public

  def tty?
    false
  end
  alias_method :isatty, :tty?

  def sync
    true
  end

  def sync=(val)
    val
  end

  def fsync
    0
  end

  def flush
    self
  end
end
