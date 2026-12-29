class Tadoru < Formula
  desc "DNS server for a home network that blocks ads and serves local names"
  homepage "https://tadorudns.com"
  url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.8/tadoru-0.1.0-alpha.8-macos-arm64.tar.gz"
  version "0.1.0-alpha.8"
  sha256 "2bd2b24a46249800c64a5425230cc90efd476b5c8790a72c704fe03ba7ae42e6"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.8/tadoru-0.1.0-alpha.8-linux-arm64.tar.gz"
      sha256 "75df8d6791c0baf5fa192405013ba016de4bc7f6a2dd8f8f28d62f8eb7aa89d1"
    end
    on_intel do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.8/tadoru-0.1.0-alpha.8-linux-amd64.tar.gz"
      sha256 "ebe9e7d24e93387fa1dd85b68173c99a075b209e1ef4de66ac12b068600926ee"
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
