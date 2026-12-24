class Tadoru < Formula
  desc "DNS server for a home network that blocks ads and serves local names"
  homepage "https://tadorudns.com"
  url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.5/tadoru-0.1.0-alpha.5-macos-arm64.tar.gz"
  version "0.1.0-alpha.5"
  sha256 "92fcaa98296a4d2c3e268c7cab308f11b95b3113d8f9f8aad757c56ea90d0c22"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.5/tadoru-0.1.0-alpha.5-linux-arm64.tar.gz"
      sha256 "d63716a9e0b75add121a9b32302ad7b363a5b66e9852218b039c6543f4995c02"
    end
    on_intel do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.5/tadoru-0.1.0-alpha.5-linux-amd64.tar.gz"
      sha256 "6776fd8b4f778d80d7723f4662748cb4b1a9238903002150258967b734806989"
    end
  end

  def install
    bin.install "tadoru"
    (libexec/"tadoru-service").write <<~SH
      #!/bin/sh
      ulimit -n 16384
      exec "#{opt_bin}/tadoru" --data-dir "#{var}/tadoru" --runtime-dir "#{var}/tadoru/run"
    SH
    chmod 0755, libexec/"tadoru-service"
  end

  def caveats
    <<~EOS
      The service keeps its configuration and its state in:
        #{var}/tadoru
      After its first start, this file holds the one-time setup token:
        #{var}/tadoru/state/setup-token
      A command needs the same directories, for example:
        tadoru health --data-dir #{var}/tadoru --runtime-dir #{var}/tadoru/run
      The service answers on 127.0.0.1:5300. It runs as your user, which cannot use port 53.
    EOS
  end

  service do
    run opt_libexec/"tadoru-service"
    keep_alive successful_exit: false
    throttle_interval 10
    log_path var/"log/tadoru.log"
    error_log_path var/"log/tadoru.log"
  end

  test do
    assert_match "tadoru #{version} (", shell_output("#{bin}/tadoru --version")
  end
end
