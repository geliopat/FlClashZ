package core

import (
	"errors"
	"sync"
)

const scopedGeoResultLimit = 128

type scopedGeoResult struct {
	params ScopedGeoUpdateParams
	status ScopedGeoUpdateStatus
}

type scopedGeoResultStore struct {
	mu sync.Mutex
	items map[string]scopedGeoResult
	completed []string
}

var scopedGeoResults = scopedGeoResultStore{items: make(map[string]scopedGeoResult)}

func (s *scopedGeoResultStore) begin(params ScopedGeoUpdateParams) error {
	s.mu.Lock()
	defer s.mu.Unlock()
	if _, exists := s.items[params.RequestID]; exists {
		return errors.New("duplicate scoped geodata request ID")
	}
	for len(s.items) >= scopedGeoResultLimit && len(s.completed) > 0 {
		delete(s.items, s.completed[0])
		s.completed = s.completed[1:]
	}
	if len(s.items) >= scopedGeoResultLimit {
		return errors.New("scoped geodata result registry busy")
	}
	s.items[params.RequestID] = scopedGeoResult{
		params: params,
		status: ScopedGeoUpdateStatus{
			Scope: params.Scope, ProfileID: params.ProfileID, RequestID: params.RequestID,
			GeoUpdateStatus: GeoUpdateStatus{Type: params.Type, Updating: true},
		},
	}
	return nil
}

func (s *scopedGeoResultStore) finish(params ScopedGeoUpdateParams, status ScopedGeoUpdateStatus) {
	if params.RequestID == "" {
		return
	}
	s.mu.Lock()
	defer s.mu.Unlock()
	entry, exists := s.items[params.RequestID]
	if !exists || entry.params != params || !entry.status.Updating || status.Updating {
		return
	}
	entry.status = status
	s.items[params.RequestID] = entry
	s.completed = append(s.completed, params.RequestID)
}

func (s *scopedGeoResultStore) get(params ScopedGeoUpdateParams) *ScopedGeoUpdateStatus {
	s.mu.Lock()
	defer s.mu.Unlock()
	entry, exists := s.items[params.RequestID]
	if !exists || entry.params != params {
		return nil
	}
	status := entry.status
	return &status
}

func handleGetScopedGeoUpdateStatus(params ScopedGeoUpdateParams) *ScopedGeoUpdateStatus {
	return scopedGeoResults.get(params)
}
