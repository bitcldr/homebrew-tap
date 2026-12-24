class Tadoru < Formula
  desc "DNS server for a home network that blocks ads and serves local names"
  homepage "https://tadorudns.com"
  url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.3/tadoru-0.1.0-alpha.3-macos-arm64.tar.gz"
  version "0.1.0-alpha.3"
  sha256 "d9c9c84ec6c72fa4dc5a714c83d783f5247b4441b37cbb593174352b1d9ef7e1"
  license "Apache-2.0"

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :ventura
  end

  on_linux do
    on_arm do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.3/tadoru-0.1.0-alpha.3-linux-arm64.tar.gz"
      sha256 "0585469326e092d08c2ab61108caf30e9a70e35a4b15df3e84435954ada97621"
    end
    on_intel do
      url "https://github.com/bitcldr/tadoru/releases/download/v0.1.0-alpha.3/tadoru-0.1.0-alpha.3-linux-amd64.tar.gz"
      sha256 "32270d30e96a40de6c61b3d85bb21a91084d33e8fd708e1870d7fc7bbf05d6b0"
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
