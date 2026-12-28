use std::{
    sync::{
        Arc, Mutex,
        atomic::{AtomicBool, Ordering},
    },
    thread,
};

use soukoban::{prelude::*, solver::Solver};

use crate::{
    enums::{algorithm::Algorithm, strategy::Strategy},
    observers::{BestSnapshot, BestState, SearchStats},
};

/// Solver thread stack size in bytes (64 MB).
const SOLVER_STACK_SIZE: usize = 64 * 1024 * 1024;

pub struct SolverWorker {
    /// Active solver instance.
    solver: Option<Solver>,
    /// Shared storage for the background solver result.
    result: Arc<Mutex<Option<Result<Actions, SearchError>>>>,
    /// Statistics of the running or last search.
    stats: SearchStats,
    /// Best state of the running or last search.
    best: BestState,
    /// Flag indicating that cancellation was requested for the current run.
    cancelled: Arc<AtomicBool>,
    /// Flag indicating that the solver thread has finished.
    done: Arc<AtomicBool>,
    /// Handle to the solver thread.
    handle: Option<thread::JoinHandle<()>>,
}

impl SolverWorker {
    /// Creates an idle worker.
    pub fn new() -> Self {
        Self {
            solver: None,
            result: Arc::new(Mutex::new(None)),
            stats: SearchStats::new(),
            best: BestState::new(),
            cancelled: Arc::new(AtomicBool::new(false)),
            done: Arc::new(AtomicBool::new(false)),
            handle: None,
        }
    }

    /// Starts solving in a background thread with a custom stack size.
    pub fn start(&mut self, map: Map, algorithm: Algorithm, strategy: Strategy) {
        self.cancel();

        let result_slot = Arc::clone(&self.result);
        let done_flag = Arc::clone(&self.done);
        let cancelled = Arc::new(AtomicBool::new(false));
        self.cancelled = Arc::clone(&cancelled);

        done_flag.store(false, Ordering::Release);
        *result_slot.lock().unwrap() = None;

        let solver = Solver::new(map, strategy.into());
        self.solver = Some(solver.clone());

        let stats = SearchStats::new();
        self.stats = stats.clone();
        let best = BestState::new();
        self.best = best.clone();

        let handle = thread::Builder::new()
            .name("solver".into())
            .stack_size(SOLVER_STACK_SIZE)
            .spawn(move || {
                let result = if cancelled.load(Ordering::Acquire) {
                    Err(SearchError::Interrupted)
                } else {
                    solver.search_with_observer(algorithm.into(), &mut (stats, best))
                };
                *result_slot.lock().unwrap() = Some(result);
                done_flag.store(true, Ordering::Release);
            })
            .expect("failed to spawn solver thread");

        self.handle = Some(handle);
    }

    /// Returns the statistics of the running or last search.
    pub fn stats(&self) -> &SearchStats {
        &self.stats
    }

    /// Returns the best state observed by the running or last search.
    pub fn best(&self) -> Option<BestSnapshot> {
        self.best.snapshot()
    }

    /// Polls for the solver result.
    ///
    /// Returns `Some` if the solver finished, otherwise `None`.
    pub fn poll(&mut self) -> Option<Result<Actions, SearchError>> {
        if !self.done.load(Ordering::Acquire) {
            return None;
        }

        if let Some(handle) = self.handle.take() {
            let _ = handle.join();
        }
        self.solver = None;

        self.result.lock().unwrap().take()
    }

    /// Cancels the running solve, blocking until it stops.
    ///
    /// The interrupted result is left in place for [`Self::poll`] to report.
    pub fn cancel(&mut self) {
        self.cancelled.store(true, Ordering::Release);
        if let Some(solver) = self.solver.take() {
            solver.request_stop();
        }
        if let Some(handle) = self.handle.take() {
            // Wait for the solver thread to exit.
            let _ = handle.join();
        }
    }
}

impl Drop for SolverWorker {
    fn drop(&mut self) {
        self.cancel();
    }
}
