class Tadoru < Formula
  desc "DNS server for a home network that blocks ads and serves local names"
  homepage "https://tadorudns.com"
  url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.10/tadoru-0.1.0-alpha.10-macos-arm64.tar.gz"
  version "0.1.0-alpha.10"
  sha256 "be333faacfc6da2bc8eae9f8d067729b51da33333639d316463a9b566a704350"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.10/tadoru-0.1.0-alpha.10-linux-arm64.tar.gz"
      sha256 "f3f6a3cd52bfeb712ff9943cfbea43a42db0c8806bc251b8ca58d090b5d7f0af"
    end
    on_intel do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.10/tadoru-0.1.0-alpha.10-linux-amd64.tar.gz"
      sha256 "732f34af866ef0c0c4bf47a0116007e3607dca547e751ac6e84a24df2b627f33"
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
