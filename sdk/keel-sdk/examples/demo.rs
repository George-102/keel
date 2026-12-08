use keel_sdk::{DemoRunner, MemoryStore};

fn main() {
    let mut store = MemoryStore::default();
    let runner = DemoRunner::new();
    let count = runner.run(&mut store, "public-demo", "这个项目用什么语言？");

    println!("keel public SDK demo：{count} 个事件");
    for event in store.events() {
        println!(
            "{:>2} {} {}",
            event.seq,
            event.event_type.as_str(),
            event.payload
        );
    }
}
