cargo build --release --features browser-native
zeroclaw service stop
cp target/release/zeroclaw /home/cleber_rodrigues/.cargo/bin/zeroclaw
zeroclaw service start
