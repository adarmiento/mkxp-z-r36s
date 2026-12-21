#!/usr/bin/env ruby
# Unit test for tools/optimize-infinite-fusion.rb (PR #2).
# Run with: ruby tools/test_optimize_infinite_fusion.rb
require "fileutils"
require "tmpdir"

SCRIPT = File.expand_path("optimize-infinite-fusion.rb", File.dirname(__FILE__))

def assert(cond, msg)
  raise "FAIL: #{msg}" unless cond
end

Dir.mktmpdir do |dir|
  data = File.join(dir, "Data")
  scripts = File.join(data, "Scripts")
  sprites = File.join(data, "sprites")
  FileUtils.mkdir_p(File.join(scripts, "001_Technical"))
  FileUtils.mkdir_p(File.join(scripts, "003_Game processing"))
  FileUtils.mkdir_p(File.join(scripts, "052_InfiniteFusion", "Menus"))
  FileUtils.mkdir_p(sprites)

  key = [0x11, 0x22, 0x33, 0x44, 0x55, 0x66, 0x77, 0x88,
         0x99, 0xAA, 0xBB, 0xCC, 0xDD, 0xEE, 0xFF, 0x00]
  xor_fn = lambda do |bytes|
    bytes.unpack("C*").each_with_index.map { |b, i| b ^ key[i % 16] }.pack("C*")
  end

  File.write(
    File.join(scripts, "001_Technical", "000_Encryption.rb"),
    "module Encryption\n  ENCRYPTION_KEY = #{key.inspect}\n  def self.xor(data)\n    data\n  end\nend\n"
  )
  File.write(
    File.join(scripts, "001_Technical", "003_Intl_Messages.rb"),
    "class Messages\n  def loadMessageFile(filename)\n    raw = File.open(filename, 'rb') { |f| f.read }\n    @messages = Marshal.load(Encryption.xor(raw))\n  end\nend\n"
  )
  File.write(
    File.join(scripts, "003_Game processing", "001_StartGame.rb"),
    "module Game\n  def self.initialize\n    pbLoadBattleAnimations\n  end\nend\n"
  )
  File.write(
    File.join(scripts, "052_InfiniteFusion", "Menus", "IntroScreen.rb"),
    "class Scene_Intro\n  def main\n    playIntroCinematic\n  end\nend\n"
  )

  # Build an encrypted Data/messages.dat with a sparse 12,000-element section
  sparse = Array.new(12_000, "")
  sparse[1] = "Bulbasaur"
  sparse[11_500] = "Triple"
  plain_msgs = [[], sparse]
  File.binwrite(File.join(data, "messages.dat"), xor_fn.call(Marshal.dump(plain_msgs)))

  File.write(File.join(sprites, "CUSTOM_SPRITES"), "1.2.png\n1.2a.png\n")
  File.write(File.join(sprites, "BASE_SPRITES"), "1.png\n1a.png\n")

  # Dry run leaves files untouched
  assert(system("ruby", SCRIPT, "--dry-run", dir), "dry-run failed")
  assert(!File.exist?(File.join(sprites, "CUSTOM_SPRITES.rxdata")), "dry-run should not write cache")

  # Real run compacts sparse table, pre-decrypts, builds caches, creates skip-intro.txt
  assert(system("ruby", SCRIPT, "--skip-intro", dir), "optimizer run failed")
  reloaded_raw = File.binread(File.join(data, "messages.dat"))
  assert(reloaded_raw.getbyte(0) == 4 && reloaded_raw.getbyte(1) == 8, "messages.dat should be plain Marshal")
  reloaded = Marshal.load(reloaded_raw)
  assert(reloaded[1].is_a?(Hash) && reloaded[1][1] == "Bulbasaur" && reloaded[1][11_500] == "Triple", "sparse section compacted to Hash")
  assert(File.exist?(File.join(data, "messages.dat.bak")), "backup created")
  assert(File.exist?(File.join(sprites, "CUSTOM_SPRITES.rxdata")), "CUSTOM_SPRITES.rxdata created")
  assert(File.exist?(File.join(sprites, "BASE_SPRITES.rxdata")), "BASE_SPRITES.rxdata created")
  assert(File.exist?(File.join(dir, "skip-intro.txt")), "skip-intro.txt created")
  assert(File.read(File.join(scripts, "052_InfiniteFusion", "Menus", "IntroScreen.rb")).include?("skip-intro.txt"), "IntroScreen patched")
end

puts "PASS: test_optimize_infinite_fusion (10 assertions)"
