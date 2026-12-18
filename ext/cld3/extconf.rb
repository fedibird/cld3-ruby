# Copyright 2017 Akihiko Odaki <akihiko.odaki@gmail.com>
# All Rights Reserved.
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#==============================================================================

require "mkmf"
require "fileutils"

# A Bundler git checkout bypasses rake prepare. Copy the same pinned CLD3
# sources as the packaged gem, without invoking Git or downloading at build time.
if File.file?(File.join(__dir__, "sources.rb"))
  require_relative "sources"
  src = File.join(__dir__, "ext", "src")
  abort "Missing CLD3 submodule. Set submodules: true in the Gemfile." unless File.file?(File.join(src, "base.cc"))
  CLD3_BUILD_SOURCES.each do |name|
    FileUtils.cp(File.join(src, name), File.basename(name))
  end
end

def ln_fallback(source, destination)
  FileUtils.ln(source, destination)
rescue
  begin
    FileUtils.ln_s(source, destination)
  rescue
    FileUtils.cp(source, destination)
  end
end

FileUtils.mkdir_p("script_span")

[
  "fixunicodevalue.h",
  "generated_ulscript.h",
  "getonescriptspan.h",
  "integral_types.h",
  "offsetmap.h",
  "port.h",
  "stringpiece.h",
  "text_processing.h",
  "utf8acceptinterchange.h",
  "utf8prop_lettermarkscriptnum.h",
  "utf8repl_lettermarklower.h",
  "utf8scannot_lettermarkspecial.h",
  "utf8statetable.h"
].each {|name|
  ln_fallback("#{name}", "script_span/#{name}")
}

$CXXFLAGS += " -fvisibility=hidden -std=c++17"
create_makefile("cld3_ext")
