# frozen_string_literal: true

require 'spec_helper'

describe 'baseline::journald' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }
      let(:pre_condition) { 'include baseline' }
      let(:hiera_config) { 'spec/fixtures/hiera/hiera.yaml' }
      let(:dropin) { '/etc/systemd/journald.conf.d/60-baseline.conf' }

      it { is_expected.to compile.with_all_deps }

      it('hl-journal-001: journald is running') { is_expected.to contain_service('systemd-journald').with_ensure('running') }

      it('hl-journal-002: systemd-journal-remote is purged') do
        is_expected.to contain_package('systemd-journal-remote').with_ensure('purged')
      end

      it 'hl-journal-003, hl-journal-004: persistent and compressed, in the [Journal] section' do
        is_expected.to contain_file(dropin)
          .with(owner: 'root', group: 'root', mode: '0644')
          .with_content(%r{^\[Journal\]\nStorage=persistent\nCompress=yes\n})
          .that_notifies('Service[systemd-journald]')
      end

      it 'leaves ForwardToSyslog to rsyslog\'s own drop-in' do
        is_expected.to contain_file(dropin).without_content(%r{ForwardToSyslog})
      end
    end
  end
end
