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

require "rake/clean"
require "rubygems"
require "rubygems/package"

ENV["RBS_TEST_TARGET"] = "CLD3::*"

require_relative "ext/cld3/sources"
ext_name = FileList[*CLD3_BUILD_SOURCES]

int_path = FileList[
  "Gemfile",
  "LICENSE",
  "README.md",
  "Steepfile",
  "cld3.gemspec",
  "ext/cld3/cld_3/protos/feature_extractor.pb.h",
  "ext/cld3/cld_3/protos/sentence.pb.h",
  "ext/cld3/cld_3/protos/task_spec.pb.h",
  "ext/cld3/extconf.rb",
  "ext/cld3/cld3_ext.def",
  "ext/cld3/nnet_language_identifier_c.cc",
  "lib/cld3.rb",
  "sig/cld3.rbs",
  "spec/cld3_spec.rb"
]

ext_intermediate = ext_name.pathmap("intermediate/ext/cld3/%p")
int_intermediate = int_path.pathmap("intermediate/%p")

desc "Run the default task"
task :default => :package

desc "Run the tests"
task "spec" => "intermediate/ext/cld3/Makefile" do
  sh "make -C intermediate/ext/cld3 install sitearchdir=../../lib sitelibdir=../../lib"
  sh "cd intermediate && rspec"
end

desc "Run Steep"
task "steep" => :prepare do
  sh "cd intermediate && steep check"
end

file "intermediate/ext/cld3/Makefile" => :prepare do
  sh "cd intermediate/ext/cld3 && ruby extconf.rb"
end

task :package => :prepare do
  chdir "intermediate" do
    Gem::Package.build Gem::Specification.load("cld3.gemspec")
  end
end

desc "Prepare files for building gem and testing in intermediate directory"
task :prepare =>
    ext_intermediate + int_intermediate << "intermediate/LICENSE_CLD3" do
  rm_rf "intermediate/ext/cld3/script_span"
end

ext_name.each { |name|
  file File.join("intermediate/ext/cld3", name) =>
      [ File.join("ext/cld3/ext/src", name), "intermediate/ext/cld3" ] do |t|
    cp t.sources[0], t.sources[1], preserve: true
  end
}

int_path.each { |path|
  target_file_path = File.join("intermediate", path)
  target_directory_path = File.dirname(target_file_path)

  file target_file_path => [ File.join(path), target_directory_path ] do |t|
    cp t.sources[0], t.name
  end

  directory target_directory_path
}

file "intermediate/LICENSE_CLD3" =>
    [ "ext/cld3/ext/LICENSE", "intermediate" ] do |t|
  cp t.sources[0], t.name
end

directory "intermediate"
directory "intermediate/ext/cld3"

CLEAN.include("intermediate/LICENSE_CLD3")
CLEAN.include("intermediate/cld3-*.gem")
CLEAN.include("intermediate/ext")
CLEAN.include(int_intermediate)

CLOBBER.include("intermediate")
