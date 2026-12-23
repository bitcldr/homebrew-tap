class Tadoru < Formula
  desc "DNS server for a home network that blocks ads and serves local names"
  homepage "https://tadorudns.com"
  url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.2/tadoru-0.1.0-alpha.2-macos-arm64.tar.gz"
  version "0.1.0-alpha.2"
  sha256 "4f7289e5d02f6d01f71e3b48796fb520fa69d513c19292de6738d97b84b7abde"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.2/tadoru-0.1.0-alpha.2-linux-arm64.tar.gz"
      sha256 "e5b34e9478b88da1737a64dcb37d1c9d6c52301c99f62a2f6eb321d07c883073"
    end
    on_intel do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.2/tadoru-0.1.0-alpha.2-linux-amd64.tar.gz"
      sha256 "edf6835d7ea133f7251d5436a1037ec8914609ca3b3dd732798a43b4b4bfea84"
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
