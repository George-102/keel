//! keel 公开 SDK：用 mock 端口演示公开契约，不依赖任何运行时内部实现。

#![forbid(unsafe_code)]

use keel_api::{Event, EventType, ModelPort, StorePort};

/// 最小 mock 模型：回声式回答，便于离线 demo。
#[derive(Debug, Default, Clone, Copy)]
pub struct MockModel;

impl ModelPort for MockModel {
    fn complete(&self, prompt: &str) -> String {
        format!("keel mock 已收到：{prompt}")
    }
}

/// 内存 trace store。
#[derive(Debug, Default)]
pub struct MemoryStore {
    events: Vec<Event>,
}

impl StorePort for MemoryStore {
    fn append(&mut self, event: Event) {
        self.events.push(event);
    }

    fn events(&self) -> &[Event] {
        &self.events
    }
}

/// 演示 runner：按公开事件顺序跑一轮 mock 问答。
pub struct DemoRunner<M: ModelPort> {
    model: M,
}

impl DemoRunner<MockModel> {
    pub fn new() -> Self {
        Self {
            model: MockModel,
        }
    }
}

impl Default for DemoRunner<MockModel> {
    fn default() -> Self {
        Self::new()
    }
}

impl<M: ModelPort> DemoRunner<M> {
    pub fn with_model(model: M) -> Self {
        Self { model }
    }

    /// 运行一轮，返回写入 store 的事件数量。
    pub fn run(
        &self,
        store: &mut dyn StorePort,
        session_id: &str,
        question: &str,
    ) -> usize {
        let mut seq = store.events().len() as u64 + 1;

        let emit = |store: &mut dyn StorePort, seq: u64, ty: EventType, payload: &str| {
            store.append(Event::new(session_id, seq, ty, payload));
        };

        emit(store, seq, EventType::SessionStart, "{}");
        seq += 1;
        emit(store, seq, EventType::UserMessage, &format!("{{\"text\":{question:?}}}"));
        seq += 1;

        let answer = self.model.complete(question);
        emit(store, seq, EventType::ModelResponse, &format!("{{\"text\":{answer:?}}}"));
        seq += 1;

        emit(store, seq, EventType::SessionEnd, "{\"status\":\"completed\"}");
        store.events().len()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn demo_emits_four_events() {
        let mut store = MemoryStore::default();
        let runner = DemoRunner::new();
        assert_eq!(runner.run(&mut store, "demo", "你好"), 4);
        assert_eq!(store.events()[0].event_type, EventType::SessionStart);
        assert_eq!(store.events()[3].event_type, EventType::SessionEnd);
    }
}
