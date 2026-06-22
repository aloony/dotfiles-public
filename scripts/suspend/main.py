#!/usr/bin/env -S uv run --script
import subprocess as sp
import time
from socket import gethostname

from contextlib import contextmanager


class DurationTimer:
    def __init__(self):
        self.start = time.perf_counter()
        self.end = None

    def stop(self):
        self.end = time.perf_counter()

    @property
    def elapsed(self):
        # returns current duration (live inside block, final outside)
        return (self.end or time.perf_counter()) - self.start

    def __str__(self):
        return f"{self.elapsed:.4f}s"

    def __float__(self):
        return self.elapsed


@contextmanager
def timeit():
    t = DurationTimer()
    yield t
    t.stop()


def main():
    with timeit() as timer:
        sp.run(
            ["systemctl", "suspend"],
            check=True,
        )
        time.sleep(10)  # so that it doesnt run twice in a row

        # Here we check elapsed time so that in case it didn't
        # wake up by itself and we later turned the pc on, it didnt automatically shutdown
        if timer.elapsed < 30 and gethostname() == "desktop":
            sp.run(["systemctl", "suspend"], check=True)


if __name__ == "__main__":
    main()
