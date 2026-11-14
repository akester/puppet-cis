# frozen_string_literal: true

require 'spec_helper'

describe 'baseline::file_permissions' do
  on_supported_os.each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }
      let(:pre_condition) { 'include baseline' }
      let(:hiera_config) { 'spec/fixtures/hiera/hiera.yaml' }

      it { is_expected.to compile.with_all_deps }

      {
        'hl-perm-001' => ['/etc/passwd', 'root', '0644'],
        'hl-perm-003' => ['/etc/group', 'root', '0644'],
        'hl-perm-005' => ['/etc/shadow', 'shadow', '0640'],
        'hl-perm-007' => ['/etc/gshadow', 'shadow', '0640'],
        'hl-perm-009' => ['/etc/shells', 'root', '0644'],
      }.each do |id, (path, group, mode)|
        it "#{id}: #{path} is root:#{group} #{mode}" do
          is_expected.to contain_file(path).with(ensure: 'file', owner: 'root', group: group, mode: mode)
        end
      end

      {
        'hl-perm-002' => ['/etc/passwd-', 'root', '0644'],
        'hl-perm-004' => ['/etc/group-', 'root', '0644'],
        'hl-perm-006' => ['/etc/shadow-', 'shadow', '0640'],
        'hl-perm-008' => ['/etc/gshadow-', 'shadow', '0640'],
        'hl-perm-010' => ['/etc/security/opasswd', 'root', '0600'],
        'hl-perm-010 ' => ['/etc/security/opasswd.old', 'root', '0600'],
      }.each do |id, (path, group, mode)|
        it "#{id.strip}: #{path} is root:#{group} #{mode} if it exists" do
          is_expected.to contain_file(path).with(owner: 'root', group: group, mode: mode).without_ensure
        end
      end
    end
  end
end
