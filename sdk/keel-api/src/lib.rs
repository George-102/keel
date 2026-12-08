//! keel 公开契约（keel-api）
//!
//! 本 crate 只描述稳定的外部形状：事件信封、工具名、权限动作/裁决、端口 trait。
//! 它不包含运行时实现，也不依赖任何内部 crate。

#![forbid(unsafe_code)]

/// 事件信封版本号；breaking change 时递增。
pub const SCHEMA_VERSION: u32 = 1;

/// 会话短 ID / 完整 UUID 的字符串表示。
pub type SessionId = String;

/// 权限动作标签（与 trace 的 `permission_decision.action` 一致）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Action {
    Read,
    Write,
    Exec,
    Net,
}

impl Action {
    pub fn as_str(self) -> &'static str {
        match self {
            Action::Read => "read",
            Action::Write => "write",
            Action::Exec => "exec",
            Action::Net => "net",
        }
    }

    pub fn parse(s: &str) -> Option<Self> {
        match s {
            "read" => Some(Action::Read),
            "write" => Some(Action::Write),
            "exec" => Some(Action::Exec),
            "net" => Some(Action::Net),
            _ => None,
        }
    }
}

/// 裁决分级来源。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Classifier {
    Privacy,
    Danger,
    Safe,
}

impl Classifier {
    pub fn as_str(self) -> &'static str {
        match self {
            Classifier::Privacy => "privacy",
            Classifier::Danger => "danger",
            Classifier::Safe => "safe",
        }
    }
}

/// 写入 trace 的裁决结果。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Decision {
    Denied,
    ApprovedOnce,
    ApprovedAlways,
    AutoApproved,
    AutoDenied,
    AutoEscalated,
}

impl Decision {
    pub fn as_str(self) -> &'static str {
        match self {
            Decision::Denied => "denied",
            Decision::ApprovedOnce => "approved_once",
            Decision::ApprovedAlways => "approved_always",
            Decision::AutoApproved => "auto_approved",
            Decision::AutoDenied => "auto_denied",
            Decision::AutoEscalated => "auto_escalated",
        }
    }
}

/// 权限钩子的确定性裁决信号；交互/审查由运行时落定。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Verdict {
    Allowed,
    NeedApproval,
    PrivacyNeedAsk,
    ReviewAgent,
    Denied,
}

/// 工作模式（管目录外文件 / 联网 / 命令）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum WorkMode {
    Ask,
    Auto,
    Unrestricted,
}

impl WorkMode {
    pub fn as_str(self) -> &'static str {
        match self {
            WorkMode::Ask => "ask",
            WorkMode::Auto => "auto",
            WorkMode::Unrestricted => "unrestricted",
        }
    }

    /// Tab 循环顺序。
    pub fn next(self) -> Self {
        match self {
            WorkMode::Ask => WorkMode::Auto,
            WorkMode::Auto => WorkMode::Unrestricted,
            WorkMode::Unrestricted => WorkMode::Ask,
        }
    }
}

/// 读取安全档（管 `.keelignore` 命中）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ReadMode {
    Normal,
    Secure,
}

impl ReadMode {
    pub fn as_str(self) -> &'static str {
        match self {
            ReadMode::Normal => "normal",
            ReadMode::Secure => "secure",
        }
    }
}

/// 裁决场景。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Scene {
    InsidePlain,
    PrivateHit,
    OutsideFile,
    Command,
    Network,
}

/// 当前策略快照（两轴 + 完全访问二次确认状态）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Policy {
    pub work_mode: WorkMode,
    pub read_mode: ReadMode,
    pub unrestricted_confirmed: bool,
}

impl Policy {
    pub fn new(work_mode: WorkMode, read_mode: ReadMode) -> Self {
        Self {
            work_mode,
            read_mode,
            unrestricted_confirmed: false,
        }
    }

    pub fn confirm_unrestricted(mut self) -> Self {
        if self.work_mode == WorkMode::Unrestricted {
            self.unrestricted_confirmed = true;
        }
        self
    }

    fn effective_work(self) -> WorkMode {
        if self.work_mode == WorkMode::Unrestricted && !self.unrestricted_confirmed {
            WorkMode::Ask
        } else {
            self.work_mode
        }
    }

    /// 与公开文档一致的两轴裁决矩阵（纯函数）。
    pub fn decide(self, scene: Scene, interactive: bool) -> Verdict {
        let escalate = |v: Verdict| {
            if interactive {
                v
            } else {
                Verdict::ReviewAgent
            }
        };
        match scene {
            Scene::InsidePlain => Verdict::Allowed,
            Scene::PrivateHit => match self.effective_work() {
                WorkMode::Unrestricted => Verdict::Allowed,
                _ => match self.read_mode {
                    ReadMode::Secure => escalate(Verdict::PrivacyNeedAsk),
                    ReadMode::Normal => Verdict::Allowed,
                },
            },
            Scene::OutsideFile | Scene::Network | Scene::Command => {
                match self.effective_work() {
                    WorkMode::Ask => escalate(Verdict::NeedApproval),
                    WorkMode::Auto => Verdict::ReviewAgent,
                    WorkMode::Unrestricted => Verdict::Allowed,
                }
            }
        }
    }
}

/// 工具名（公开 wire 形状）。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ToolName {
    Read,
    Glob,
    Grep,
    Write,
    Edit,
    Bash,
    Web,
    Todo,
    Goal,
    Eval,
}

impl ToolName {
    pub fn as_str(self) -> &'static str {
        match self {
            ToolName::Read => "read",
            ToolName::Glob => "glob",
            ToolName::Grep => "grep",
            ToolName::Write => "write",
            ToolName::Edit => "edit",
            ToolName::Bash => "bash",
            ToolName::Web => "web",
            ToolName::Todo => "todo",
            ToolName::Goal => "goal",
            ToolName::Eval => "eval",
        }
    }

    pub fn parse(s: &str) -> Option<Self> {
        match s {
            "read" => Some(ToolName::Read),
            "glob" => Some(ToolName::Glob),
            "grep" => Some(ToolName::Grep),
            "write" => Some(ToolName::Write),
            "edit" => Some(ToolName::Edit),
            "bash" => Some(ToolName::Bash),
            "web" => Some(ToolName::Web),
            "todo" => Some(ToolName::Todo),
            "goal" => Some(ToolName::Goal),
            "eval" => Some(ToolName::Eval),
            _ => None,
        }
    }
}

/// trace 事件类型。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum EventType {
    SessionStart,
    SessionEnd,
    UserMessage,
    ModelResponse,
    ToolCall,
    ToolResult,
    PermissionDecision,
    Error,
    TurnState,
    TodoUpdate,
    PlanUpdate,
    ContextTruncated,
    Compaction,
    Hook,
    Subagent,
    Checkpoint,
}

impl EventType {
    pub fn as_str(self) -> &'static str {
        match self {
            EventType::SessionStart => "session_start",
            EventType::SessionEnd => "session_end",
            EventType::UserMessage => "user_message",
            EventType::ModelResponse => "model_response",
            EventType::ToolCall => "tool_call",
            EventType::ToolResult => "tool_result",
            EventType::PermissionDecision => "permission_decision",
            EventType::Error => "error",
            EventType::TurnState => "turn_state",
            EventType::TodoUpdate => "todo_update",
            EventType::PlanUpdate => "plan_update",
            EventType::ContextTruncated => "context_truncated",
            EventType::Compaction => "compaction",
            EventType::Hook => "hook",
            EventType::Subagent => "subagent",
            EventType::Checkpoint => "checkpoint",
        }
    }
}

/// 脱敏后的事件信封。payload 为 JSON 字符串，由使用方按 schema 解析。
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Event {
    pub schema_version: u32,
    pub session_id: SessionId,
    pub seq: u64,
    pub ts: String,
    pub event_type: EventType,
    pub payload: String,
}

impl Event {
    pub fn new(
        session_id: impl Into<SessionId>,
        seq: u64,
        event_type: EventType,
        payload: impl Into<String>,
    ) -> Self {
        Self {
            schema_version: SCHEMA_VERSION,
            session_id: session_id.into(),
            seq,
            ts: "1970-01-01T00:00:00Z".to_string(),
            event_type,
            payload: payload.into(),
        }
    }

    /// 供 mock/store 使用的时间戳设置器。
    pub fn with_ts(mut self, ts: impl Into<String>) -> Self {
        self.ts = ts.into();
        self
    }
}

/// 模型端口（同步最小形状，扩展实现可包装异步运行时）。
pub trait ModelPort {
    fn complete(&self, prompt: &str) -> String;
}

/// trace/store 端口（公开最小形状）。
pub trait StorePort {
    fn append(&mut self, event: Event);
    fn events(&self) -> &[Event];
}

/// 权限钩子端口（确定性信号）。
pub trait PermHookPort {
    fn check(&self, action: Action, target: &str) -> Verdict;
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn policy_matrix_basics() {
        let p = Policy::new(WorkMode::Ask, ReadMode::Normal);
        assert_eq!(p.decide(Scene::InsidePlain, true), Verdict::Allowed);
        assert_eq!(p.decide(Scene::OutsideFile, true), Verdict::NeedApproval);
        assert_eq!(p.decide(Scene::OutsideFile, false), Verdict::ReviewAgent);

        let p = Policy::new(WorkMode::Unrestricted, ReadMode::Secure);
        assert_eq!(p.decide(Scene::OutsideFile, true), Verdict::NeedApproval);
        assert_eq!(
            p.confirm_unrestricted().decide(Scene::OutsideFile, true),
            Verdict::Allowed
        );
    }

    #[test]
    fn wire_labels_are_stable() {
        assert_eq!(Action::Read.as_str(), "read");
        assert_eq!(Decision::AutoApproved.as_str(), "auto_approved");
        assert_eq!(EventType::PermissionDecision.as_str(), "permission_decision");
        assert_eq!(ToolName::parse("grep"), Some(ToolName::Grep));
    }
}
