#!/usr/bin/env python3
"""Report the WhateverXe TGL reset/recovery state after a boot."""
import glob
import os
import re
import struct
import subprocess
import time


def run(*args):
    try:
        return subprocess.check_output(args, text=True, errors='replace')
    except Exception as exc:
        return 'ERROR: %s' % exc


def ioreg_text():
    return run('ioreg', '-l', '-w0')


def prop(text, name):
    m = re.search(r'"%s" = <([0-9a-fA-F]*)>' % re.escape(name), text)
    if m:
        return bytes.fromhex(m.group(1))
    m = re.search(r'"%s" = (Yes|No|true|false|\d+)' % re.escape(name), text)
    return m.group(1) if m else None


def words(data):
    if not data:
        return []
    return list(struct.unpack('<%dQ' % (len(data) // 8), data))


def show_scalar(text, name):
    print('%-32s %s' % (name + ':', prop(text, name) or 'absent'))


def main():
    text = ioreg_text()
    print('=== boot')
    print('now              :', time.strftime('%Y-%m-%d %H:%M:%S'))
    print('kern.boottime    :', run('sysctl', '-n', 'kern.boottime').strip())
    print('boot-args        :', run('nvram', 'boot-args').strip())
    print('\n=== admission')
    for key in ('TGLAcceleratorAdmissionReady', 'TGLRecoverySinglePassRequested',
                'TGLRecoverySinglePassReady', 'TGLResetDomainPollReady',
                'TGLProgressBailoutReady', 'TGLAcceleratorReady'):
        show_scalar(text, key)
    print('\n=== live recovery records')
    rec = words(prop(text, 'TGLRecoveryLive'))
    print('TGLRecoveryLive words=%d calls=%s returns=%s'
          % (len(rec), rec[0] if rec else '-', rec[1] if rec else '-'))
    if rec:
        for i in range(16):
            row = rec[2 + i * 16:2 + (i + 1) * 16]
            if len(row) < 16 or not row[15]:
                continue
            (_, n, before, after, channel, ring, context, affected, index,
             fail_before, fail_after, reset_ok, stamp, target, observed, _) = row
            status = {0: 'NotRun', 1: 'Complete', 2: 'TimedOut'}.get(stamp, stamp)
            print('  #%d resetOK=%d stamp=%s target=%d observed=%d failures=%d->%d '
                  'ring=%#x context=%#x affected=%#x dt_ms=%d'
                  % (n, reset_ok, status, target, observed, fail_before, fail_after,
                     ring, context, affected, (after - before) // 1000000))
    poll = words(prop(text, 'TGLResetPollLive'))
    print('\nTGLResetPollLive words=%d calls=%s'
          % (len(poll), poll[0] if poll else '-'))
    if poll:
        for i in range(8):
            row = poll[1 + i * 8:1 + (i + 1) * 8]
            if len(row) < 8 or not row[7]:
                continue
            _, n, engine, domain, ctl_reg, ok, ts, _ = row
            print('  #%d engine=%d domain=%#x ctl_reg=%#x gdrst_ack=%d age_ms=%d'
                  % (n, engine, domain, ctl_reg, ok,
                     int(time.time() * 1000) - ts if ts else -1))

    print('\n=== restart reports')
    reports = sorted(glob.glob('/Library/Logs/DiagnosticReports/*.gpuRestart'),
                     key=os.path.getmtime)
    print('.gpuRestart count:', len(reports))
    if reports:
        newest = reports[-1]
        print('newest           :', time.strftime('%Y-%m-%d %H:%M:%S',
                                                  time.localtime(os.path.getmtime(newest))),
              os.path.basename(newest))
        print('mtime            :', int(os.path.getmtime(newest)))


if __name__ == '__main__':
    main()
